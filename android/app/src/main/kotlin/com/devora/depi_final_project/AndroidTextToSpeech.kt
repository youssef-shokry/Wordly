package com.devora.depi_final_project

import android.content.Context
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.speech.tts.Voice
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.suspendCancellableCoroutine
import java.util.UUID
import kotlin.coroutines.resume

// Owns Android's fallback TextToSpeech engine and its utterance callbacks.
internal class AndroidTextToSpeech(context: Context) {
    // Keeps the application context without retaining the activity instance.
    private val appContext = context.applicationContext

    // Reuses the initialized engine for subsequent utterances.
    private var engine: TextToSpeech? = null

    // Allows concurrent callers to await the same engine initialization.
    private var initialization: CompletableDeferred<TextToSpeech>? = null

    // Identifies the only utterance whose callbacks are allowed to complete playback.
    private var activeUtteranceId: String? = null

    // Receives completion once for the active utterance.
    private var activePlayback: kotlinx.coroutines.CancellableContinuation<Boolean>? = null

    // Prevents a late engine initialization callback from retaining a destroyed activity's engine.
    private var disposed = false

    // Selects an installed Android voice and waits until the utterance finishes.
    suspend fun speak(text: String, requestedLocale: java.util.Locale) {
        val tts = getEngine()
        val locale = SpeechLocaleResolver.fallbackCandidates(requestedLocale)
            .firstOrNull { candidate ->
                tts.setLanguage(candidate) >= TextToSpeech.LANG_AVAILABLE
            } ?: throw IllegalStateException(
            "No Android speech voice is installed for ${requestedLocale.language}.",
        )
        tts.setLanguage(locale)

        speakWithEngine(tts, text)
    }

    /** Reports whether Android has a matching installed voice that needs no network. */
    suspend fun hasOfflineVoice(requestedLocale: java.util.Locale): Boolean {
        val tts = getEngine()
        return findOfflineVoice(tts, requestedLocale) != null
    }

    /** Speaks with a locally installed Android voice and never selects a network voice. */
    suspend fun speakOffline(text: String, requestedLocale: java.util.Locale) {
        val tts = getEngine()
        val voice = findOfflineVoice(tts, requestedLocale)
            ?: throw IllegalStateException(
                "No offline Android speech voice is installed for ${requestedLocale.language}.",
            )
        tts.voice = voice
        tts.setLanguage(voice.locale)
        speakWithEngine(tts, text)
    }

    private suspend fun speakWithEngine(tts: TextToSpeech, text: String) {
        val succeeded = suspendCancellableCoroutine<Boolean> { continuation ->
            val utteranceId = UUID.randomUUID().toString()
            activeUtteranceId = utteranceId
            activePlayback = continuation
            continuation.invokeOnCancellation {
                if (activeUtteranceId == utteranceId) {
                    activeUtteranceId = null
                    activePlayback = null
                    tts.stop()
                }
            }
            val result = tts.speak(
                text,
                TextToSpeech.QUEUE_FLUSH,
                null,
                utteranceId,
            )
            if (result == TextToSpeech.ERROR) finish(utteranceId, false)
        }
        if (!succeeded) throw IllegalStateException("Android could not play speech.")
    }

    private suspend fun findOfflineVoice(
        tts: TextToSpeech,
        requestedLocale: java.util.Locale,
    ): Voice? {
        val candidates = SpeechLocaleResolver.fallbackCandidates(requestedLocale)
        val installedVoices = tts.voices.orEmpty()
        return candidates.firstNotNullOfOrNull { candidate ->
            installedVoices.firstOrNull { voice ->
                !voice.isNetworkConnectionRequired &&
                    voice.locale.language.equals(candidate.language, ignoreCase = true) &&
                    (candidate.country.isEmpty() ||
                        voice.locale.country.isEmpty() ||
                        voice.locale.country.equals(candidate.country, ignoreCase = true))
            }
        }
    }

    // Returns an existing engine or initializes one and waits for its readiness callback.
    private suspend fun getEngine(): TextToSpeech {
        engine?.let { return it }
        val pending = initialization ?: createEngineInitialization()
        return pending.await()
    }

    // Creates one engine and attaches a listener that filters callbacks by utterance ID.
    private fun createEngineInitialization(): CompletableDeferred<TextToSpeech> {
        val result = CompletableDeferred<TextToSpeech>()
        initialization = result
        lateinit var candidate: TextToSpeech
        candidate = TextToSpeech(appContext) { status ->
            if (disposed) {
                candidate.shutdown()
                return@TextToSpeech
            }
            if (status != TextToSpeech.SUCCESS) {
                candidate.shutdown()
                initialization = null
                result.completeExceptionally(
                    IllegalStateException("Android TextToSpeech initialization failed."),
                )
                return@TextToSpeech
            }
            candidate.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) = Unit

                override fun onDone(utteranceId: String?) {
                    utteranceId?.let { finish(it, true) }
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    utteranceId?.let { finish(it, false) }
                }

                override fun onError(utteranceId: String?, errorCode: Int) {
                    utteranceId?.let { finish(it, false) }
                }
            })
            engine = candidate
            result.complete(candidate)
        }
        return result
    }

    // Completes only the utterance that still owns the active continuation.
    private fun finish(utteranceId: String, succeeded: Boolean) {
        if (activeUtteranceId != utteranceId) return
        activeUtteranceId = null
        val continuation = activePlayback
        activePlayback = null
        if (continuation?.isActive == true) continuation.resume(succeeded)
    }

    // Clears the active identifier before stop so engine callbacks cannot finish twice.
    fun stop() {
        val playback = activePlayback
        activeUtteranceId = null
        activePlayback = null
        engine?.stop()
        playback?.cancel(CancellationException("Speech playback stopped"))
    }

    // Stops playback, cancels pending initialization, and releases the native engine.
    fun dispose() {
        disposed = true
        stop()
        initialization?.cancel()
        initialization = null
        engine?.shutdown()
        engine = null
    }
}
