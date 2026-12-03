package com.devora.depi_final_project

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** Exposes offline recognition and original-only session recording to Flutter. */
internal class ConversationSpeechChannelHandler(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val methodChannel = MethodChannel(messenger, "wordly/conversation_audio")
    private val eventChannel = EventChannel(messenger, "wordly/conversation_audio/events")
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile private var eventSink: EventChannel.EventSink? = null
    private var permissionResult: MethodChannel.Result? = null
    private val controller = OfflineSpeechRecognitionController(activity) { event ->
        mainHandler.post { eventSink?.success(event) }
    }

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestMicrophonePermission" -> requestMicrophonePermission(result)
            "checkRecognition" -> runAsync(result) {
                controller.checkRecognition(call.argument<String>("locale").orEmpty())
            }
            "prepareRecognition" -> runAsync(result) {
                controller.prepareRecognition(call.argument<String>("locale").orEmpty())
            }
            "startSession" -> runSafely(result) {
                controller.startSession(call.argument<String>("sessionId").orEmpty())
            }
            "startTurn" -> runAsync(result) {
                controller.startTurn(
                    call.argument<String>("locale").orEmpty(),
                    call.argument<Boolean>("useVosk") ?: false,
                )
                null
            }
            "stopTurn" -> runAsync(result) { controller.stopTurn() }
            "cancelTurn" -> runAsync(result) {
                controller.cancelTurn()
                null
            }
            "endSession" -> runAsync(result) { controller.endSession() }
            else -> result.notImplemented()
        }
    }

    private fun requestMicrophonePermission(result: MethodChannel.Result) {
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        if (permissionResult != null) {
            result.error("permission_pending", "Microphone permission is already being requested.", null)
            return
        }
        permissionResult = result
        activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), PERMISSION_REQUEST_CODE)
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode != PERMISSION_REQUEST_CODE) return
        val granted = permissions.indices.any { index ->
            permissions[index] == Manifest.permission.RECORD_AUDIO &&
                grantResults.getOrNull(index) == PackageManager.PERMISSION_GRANTED
        }
        permissionResult?.success(granted)
        permissionResult = null
    }

    private fun runSafely(result: MethodChannel.Result, action: () -> Any?) {
        try {
            result.success(action())
        } catch (error: Exception) {
            result.error("conversation_audio", error.message ?: "Could not access session audio.", null)
        }
    }

    private fun runAsync(result: MethodChannel.Result, action: suspend () -> Any?) {
        scope.launch {
            try {
                result.success(action())
            } catch (error: Exception) {
                result.error("conversation_speech", error.message ?: "Offline speech failed.", null)
            }
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        permissionResult?.error("activity_closed", "The app closed before microphone access was granted.", null)
        permissionResult = null
        scope.launch {
            controller.dispose()
            scope.cancel()
        }
        eventSink = null
    }

    companion object {
        private const val PERMISSION_REQUEST_CODE = 8_421
    }
}
