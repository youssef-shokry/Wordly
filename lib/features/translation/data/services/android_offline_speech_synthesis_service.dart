import 'package:flutter/services.dart';

import '../../domain/services/conversation_services.dart';

/// Requests offline voice preparation and playback from the Android TTS bridge.
class AndroidOfflineSpeechSynthesisService implements SpeechSynthesisService {
  static const MethodChannel _channel = MethodChannel('wordly/genai_tts');

  @override
  Future<bool> prepareOfflineVoice(String languageCode) async =>
      await _channel.invokeMethod<bool>('prepareOfflineVoice', {
        'languageCode': languageCode,
      }) ??
      false;

  @override
  Future<void> speakOffline({
    required String text,
    required String languageCode,
  }) => _channel.invokeMethod<void>('speakOffline', {
    'text': text,
    'languageCode': languageCode,
  });

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  @override
  Future<void> dispose() => stop();
}
