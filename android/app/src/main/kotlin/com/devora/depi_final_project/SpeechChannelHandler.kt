package com.devora.depi_final_project

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

// Translates Flutter method calls into requests for the speech controller.
internal class SpeechChannelHandler(
    context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    // Uses the channel name shared with TranslationSpeechService in Dart.
    private val channel = MethodChannel(messenger, "wordly/genai_tts")

    // Owns speech synthesis and platform fallback behavior.
    private val synthesizer = SpeechSynthesizerController(context)

    // Tracks the Flutter response that belongs to the active speech request.
    private var activeResult: MethodChannel.Result? = null

    // Installs this instance as the channel's method handler.
    init {
        channel.setMethodCallHandler(this)
    }

    // Routes each supported method and returns a clear response for invalid calls.
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> handleSpeak(call, result)
            "speakOffline" -> handleSpeak(call, result, offlineOnly = true)
            "prepareOfflineVoice" -> handlePrepareOfflineVoice(call, result)
            "stop" -> handleStop(result)
            else -> result.notImplemented()
        }
    }

    // Validates input, completes any replaced request, and starts a new utterance.
    private fun handleSpeak(
        call: MethodCall,
        result: MethodChannel.Result,
        offlineOnly: Boolean = false,
    ) {
        val text = call.argument<String>("text")?.trim().orEmpty()
        val languageCode = call.argument<String>("languageCode")
            ?.trim()
            ?.lowercase(Locale.ROOT)
            .orEmpty()
        if (text.isEmpty() || languageCode.isEmpty()) {
            result.error("invalid_input", "Text and language are required", null)
            return
        }

        cancelActive("stopped", "Speech playback replaced")
        activeResult = result
        val onComplete: (Boolean, String?) -> Unit = { succeeded, message ->
            if (activeResult === result) {
                activeResult = null
                if (succeeded) {
                    result.success(true)
                } else {
                    result.error("speech_failed", message ?: "Speech playback failed", null)
                }
            }
        }
        if (offlineOnly) {
            synthesizer.speakOffline(text, SpeechLocaleResolver.resolve(languageCode), onComplete)
        } else {
            synthesizer.speak(text, SpeechLocaleResolver.resolve(languageCode), onComplete)
        }
    }

    private fun handlePrepareOfflineVoice(call: MethodCall, result: MethodChannel.Result) {
        val languageCode = call.argument<String>("languageCode")
            ?.trim()
            ?.lowercase(Locale.ROOT)
            .orEmpty()
        if (languageCode.isEmpty()) {
            result.error("invalid_input", "A language is required", null)
            return
        }
        synthesizer.prepareOfflineVoice(SpeechLocaleResolver.resolve(languageCode)) { ready ->
            result.success(ready)
        }
    }

    // Stops playback and returns success to the stop caller exactly once.
    private fun handleStop(result: MethodChannel.Result) {
        cancelActive("stopped", "Speech playback stopped")
        result.success(null)
    }

    // Invalidates the response before stopping engines, preventing late callbacks from replying twice.
    private fun cancelActive(code: String, message: String) {
        val previous = activeResult
        activeResult = null
        synthesizer.stop()
        previous?.error(code, message, null)
    }

    // Detaches the channel and releases all speech resources when the activity ends.
    fun dispose() {
        channel.setMethodCallHandler(null)
        cancelActive("stopped", "Speech playback was closed")
        synthesizer.dispose()
    }
}
