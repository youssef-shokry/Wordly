package com.devora.depi_final_project

import android.content.Context
import android.media.AudioAttributes
import android.speech.tts.TextToSpeech
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.texttospeech.SpeechSynthesis
import com.google.mlkit.genai.texttospeech.SpeechSynthesizer
import com.google.mlkit.genai.texttospeech.SpeechSynthesizerRequest
import com.google.mlkit.genai.texttospeech.SpeechSynthesizerResponse
import com.google.mlkit.genai.texttospeech.speechSynthesizerOptions
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.launch
import java.util.Locale

// Coordinates preferred ML Kit synthesis and the Android speech fallback.
internal class SpeechSynthesizerController(context: Context) {
    // Keeps synthesis work on the main dispatcher and isolates failures between requests.
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    // Creates the Android engine only when ML Kit cannot finish a request.
    private val androidTts = AndroidTextToSpeech(context)

    // Caches ML Kit's client for reuse while the activity is alive.
    private var mlKitClient: SpeechSynthesizer? = null

    // Holds only the currently active coroutine so replacement cancels prior work.
    private var activeJob: Job? = null

    // Runs one prepared utterance and returns its final playback result to the channel.
    fun speak(text: String, locale: Locale, onComplete: (Boolean, String?) -> Unit) {
        activeJob = scope.launch {
            try {
                if (!speakWithMlKit(text, locale)) {
                    androidTts.speak(text, locale)
                }
                onComplete(true, null)
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (error: LinkageError) {
                onComplete(false, error.message ?: "Speech playback failed")
            } catch (error: Exception) {
                onComplete(false, error.message ?: "Speech playback failed")
            }
        }
    }

    // Attempts GenAI synthesis and returns false when Android TTS should take over.
    private suspend fun speakWithMlKit(text: String, locale: Locale): Boolean {
        val client = try {
            mlKitClient ?: SpeechSynthesis.getClient(
                speechSynthesizerOptions(Locale.US),
            ).also { mlKitClient = it }
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: LinkageError) {
            return false
        } catch (_: Exception) {
            return false
        }

        return try {
            val voice = client.getSupportedVoices(locale).firstOrNull() ?: return false
            when (client.checkStatus(voice)) {
                FeatureStatus.DOWNLOADABLE -> client.download(voice).collect { }
                FeatureStatus.AVAILABLE -> Unit
                FeatureStatus.UNAVAILABLE, FeatureStatus.DOWNLOADING -> return false
                else -> return false
            }
            if (client.checkStatus(voice) != FeatureStatus.AVAILABLE) return false

            val request = SpeechSynthesizerRequest(
                input = SpeechSynthesizerRequest.Input.Text(text, voice),
                audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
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
                        "ML Kit speech synthesis failed: ${response.errorCode}",
                    )
                    is SpeechSynthesizerResponse.AudioAvailable -> Unit
                }
            }
            completed
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: LinkageError) {
            false
        } catch (_: Exception) {
            false
        }
    }

    // Stops both engines so fallback and preferred synthesis cannot overlap.
    fun stop() {
        activeJob?.cancel()
        activeJob = null
        mlKitClient?.stop()
        androidTts.stop()
    }

    // Releases coroutine and synthesizer resources owned by this controller.
    fun dispose() {
        stop()
        scope.cancel()
        mlKitClient?.close()
        mlKitClient = null
        androidTts.dispose()
    }
}
