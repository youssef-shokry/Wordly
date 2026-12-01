package com.devora.depi_final_project

import android.media.AudioAttributes
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.texttospeech.SpeechSynthesis
import com.google.mlkit.genai.texttospeech.SpeechSynthesizer
import com.google.mlkit.genai.texttospeech.SpeechSynthesizerRequest
import com.google.mlkit.genai.texttospeech.SpeechSynthesizerResponse
import com.google.mlkit.genai.texttospeech.speechSynthesizerOptions
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.launch
import java.util.Locale
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val channelName = "wordly/genai_tts"
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var synthesizer: SpeechSynthesizer? = null
    private var platformTts: TextToSpeech? = null
    private var platformTtsInitialization: CompletableDeferred<TextToSpeech>? = null
    private var activePlatformUtteranceId: String? = null
    private var activePlatformPlayback: CompletableDeferred<Boolean>? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var speakJob: Job? = null
    private var activeSpeakResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text")?.trim().orEmpty()
                        val languageCode = call.argument<String>("languageCode")
                            ?.trim()?.lowercase(Locale.ROOT).orEmpty()
                        if (text.isEmpty() || languageCode.isEmpty()) {
                            result.error("invalid_input", "Text and language are required", null)
                        } else {
                            speak(text, languageCode, result)
                        }
                    }
                    "stop" -> {
                        synthesizer?.stop()
                        speakJob?.cancel()
                        speakJob = null
                        platformTts?.stop()
                        activePlatformPlayback?.complete(false)
                        activePlatformPlayback = null
                        activePlatformUtteranceId = null
                        activeSpeakResult?.error("stopped", "Speech playback stopped", null)
                        activeSpeakResult = null
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun speak(text: String, languageCode: String, result: MethodChannel.Result) {
        speakJob?.cancel()
        platformTts?.stop()
        activePlatformPlayback?.complete(false)
        activeSpeakResult?.error("stopped", "Speech playback replaced", null)
        activeSpeakResult = result
        val locale = localeFor(languageCode)
        speakJob = scope.launch {
            try {
                var usedMlKit = false
                try {
                    val client = synthesizer ?: SpeechSynthesis.getClient(
                        speechSynthesizerOptions(Locale.US)
                    ).also { synthesizer = it }
                    val voice = client.getSupportedVoices(locale).firstOrNull()
                    if (voice != null) {
                        when (client.checkStatus(voice)) {
                            FeatureStatus.DOWNLOADABLE -> {
                                client.download(voice).collect { /* Await model readiness. */ }
                            }
                            FeatureStatus.AVAILABLE -> Unit
                            FeatureStatus.UNAVAILABLE, FeatureStatus.DOWNLOADING -> Unit
                            else -> Unit
                        }

                        if (client.checkStatus(voice) == FeatureStatus.AVAILABLE) {
                            val request = SpeechSynthesizerRequest(
                                input = SpeechSynthesizerRequest.Input.Text(text, voice),
                                audioAttributes = AudioAttributes.Builder()
                                    .setUsage(AudioAttributes.USAGE_MEDIA)
                                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                                    .build()
                            )
                            var completed = false
                            client.synthesize(request).collect { response ->
                                when (response) {
                                    is SpeechSynthesizerResponse.StatusUpdate -> {
                                        if (response.status == SpeechSynthesizerResponse.Status.DONE) {
                                            completed = true
                                        }
                                    }
                                    is SpeechSynthesizerResponse.Error -> throw IllegalStateException(
                                        "ML Kit speech synthesis failed: ${response.errorCode}"
                                    )
                                    is SpeechSynthesizerResponse.AudioAvailable -> Unit
                                }
                            }
                            usedMlKit = completed
                        }
                    }
                } catch (cancelled: CancellationException) {
                    throw cancelled
                } catch (_: LinkageError) {
                    // Some devices may not be able to load the optional GenAI runtime.
                } catch (_: Exception) {
                    // Fall back to Android's built-in TextToSpeech engine.
                }

                if (!usedMlKit) {
                    speakWithAndroidTts(text, locale)
                }
                result.success(true)
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (error: LinkageError) {
                result.error("speech_failed", error.message ?: "Speech playback failed", null)
            } catch (error: Exception) {
                result.error("speech_failed", error.message ?: "Speech playback failed", null)
            } finally {
                if (activeSpeakResult === result) {
                    activeSpeakResult = null
                    speakJob = null
                }
            }
        }
    }

    private suspend fun speakWithAndroidTts(text: String, requestedLocale: Locale) {
        val engine = getPlatformTts()
        val locale = localeCandidates(requestedLocale).firstOrNull { candidate ->
            engine.setLanguage(candidate) >= TextToSpeech.LANG_AVAILABLE
        } ?: throw IllegalStateException(
            "No Android speech voice is installed for ${requestedLocale.language}."
        )
        engine.setLanguage(locale)

        val utteranceId = UUID.randomUUID().toString()
        val playback = CompletableDeferred<Boolean>()
        activePlatformUtteranceId = utteranceId
        activePlatformPlayback = playback
        val status = engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, utteranceId)
        if (status == TextToSpeech.ERROR) {
            activePlatformUtteranceId = null
            activePlatformPlayback = null
            throw IllegalStateException("Android could not start speech playback.")
        }
        val completed = playback.await()
        activePlatformUtteranceId = null
        activePlatformPlayback = null
        if (!completed) throw IllegalStateException("Android speech playback failed.")
    }

    private suspend fun getPlatformTts(): TextToSpeech {
        platformTts?.let { return it }
        val pending = platformTtsInitialization ?: run {
            val initialization = CompletableDeferred<TextToSpeech>()
            platformTtsInitialization = initialization
            lateinit var candidate: TextToSpeech
            candidate = TextToSpeech(this) { status ->
                mainHandler.post {
                    try {
                        if (status == TextToSpeech.SUCCESS) {
                            candidate.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                                override fun onStart(utteranceId: String?) = Unit

                                override fun onDone(utteranceId: String?) {
                                    if (utteranceId == activePlatformUtteranceId) {
                                        activePlatformPlayback?.complete(true)
                                    }
                                }

                                @Deprecated("Deprecated in Java")
                                override fun onError(utteranceId: String?) {
                                    if (utteranceId == activePlatformUtteranceId) {
                                        activePlatformPlayback?.complete(false)
                                    }
                                }

                                override fun onError(utteranceId: String?, errorCode: Int) {
                                    if (utteranceId == activePlatformUtteranceId) {
                                        activePlatformPlayback?.complete(false)
                                    }
                                }
                            })
                            platformTts = candidate
                            initialization.complete(candidate)
                        } else {
                            candidate.shutdown()
                            platformTtsInitialization = null
                            initialization.completeExceptionally(
                                IllegalStateException("Android TextToSpeech initialization failed.")
                            )
                        }
                    } catch (error: Exception) {
                        candidate.shutdown()
                        platformTtsInitialization = null
                        initialization.completeExceptionally(error)
                    } catch (error: LinkageError) {
                        candidate.shutdown()
                        platformTtsInitialization = null
                        initialization.completeExceptionally(error)
                    }
                }
            }
            initialization
        }
        return pending.await()
    }

    private fun localeCandidates(locale: Locale): List<Locale> {
        val base = Locale.forLanguageTag(locale.language)
        return listOf(locale, base).distinct()
    }

    private fun localeFor(code: String): Locale = when (code) {
        "ar" -> Locale.forLanguageTag("ar-XA")
        "en" -> Locale.US
        "da" -> Locale.forLanguageTag("da-DK")
        "de" -> Locale.GERMANY
        "es" -> Locale.forLanguageTag("es-ES")
        "fr" -> Locale.FRANCE
        "hi" -> Locale.forLanguageTag("hi-IN")
        "id" -> Locale.forLanguageTag("id-ID")
        "it" -> Locale.ITALY
        "ja" -> Locale.JAPAN
        "ko" -> Locale.KOREA
        "no" -> Locale.forLanguageTag("nb-NO")
        "nl" -> Locale.forLanguageTag("nl-NL")
        "pl" -> Locale.forLanguageTag("pl-PL")
        "pt" -> Locale.forLanguageTag("pt-BR")
        "ru" -> Locale.forLanguageTag("ru-RU")
        "sv" -> Locale.forLanguageTag("sv-SE")
        "tr" -> Locale.forLanguageTag("tr-TR")
        else -> Locale.forLanguageTag(code)
    }

    override fun onDestroy() {
        speakJob?.cancel()
        scope.cancel()
        synthesizer?.close()
        synthesizer = null
        platformTts?.stop()
        platformTts?.shutdown()
        platformTts = null
        super.onDestroy()
    }
}
