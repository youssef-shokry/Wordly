package com.devora.depi_final_project

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

// Hosts Flutter and delegates speech channel work to a dedicated handler.
class MainActivity : FlutterActivity() {
    // Keeps the channel handler available for the activity's lifetime.
    private var speechChannel: SpeechChannelHandler? = null
    private var conversationSpeechChannel: ConversationSpeechChannelHandler? = null

    // Registers the Flutter engine and installs the speech channel once attached.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speechChannel = SpeechChannelHandler(this, flutterEngine.dartExecutor.binaryMessenger)
        conversationSpeechChannel = ConversationSpeechChannelHandler(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        conversationSpeechChannel?.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults,
        )
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    // Releases speech resources before the Android activity is destroyed.
    override fun onDestroy() {
        speechChannel?.dispose()
        speechChannel = null
        conversationSpeechChannel?.dispose()
        conversationSpeechChannel = null
        super.onDestroy()
    }
}
