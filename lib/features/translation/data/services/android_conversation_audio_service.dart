import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/services/conversation_services.dart';

/// Uses one native PCM microphone stream for recognition and original audio.
class AndroidConversationAudioService
    implements SpeechRecognitionService, SessionAudioRecorder {
  static const MethodChannel _methods = MethodChannel(
    'wordly/conversation_audio',
  );
  static const EventChannel _eventChannel = EventChannel(
    'wordly/conversation_audio/events',
  );

  final StreamController<SpeechRecognitionEvent> _eventController =
      StreamController<SpeechRecognitionEvent>.broadcast();
  late final StreamSubscription<Object?> _nativeEvents;

  AndroidConversationAudioService() {
    _nativeEvents = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is! Map) return;
        final values = Map<Object?, Object?>.from(event);
        _eventController.add(
          SpeechRecognitionEvent(
            type: values['type']?.toString() ?? '',
            text: values['text']?.toString() ?? '',
            audioLevel: (values['audioLevel'] as num?)?.toDouble() ?? 0,
            message: values['message']?.toString(),
            pcmChunk: values['pcm'] is Uint8List
                ? values['pcm'] as Uint8List
                : null,
          ),
        );
      },
      onError: (Object error) => _eventController.add(
        SpeechRecognitionEvent(type: 'error', message: error.toString()),
      ),
    );
  }

  @override
  Stream<SpeechRecognitionEvent> get events => _eventController.stream;

  @override
  Future<bool> requestMicrophonePermission() async =>
      await _methods.invokeMethod<bool>('requestMicrophonePermission') ?? false;

  @override
  Future<OfflineRecognitionStatus> checkOfflineSupport(String locale) async {
    final result = await _methods.invokeMethod<String>('checkRecognition', {
      'locale': locale,
    });
    return switch (result) {
      'available' => OfflineRecognitionStatus.available,
      'downloadable' => OfflineRecognitionStatus.downloadable,
      'downloading' => OfflineRecognitionStatus.downloading,
      _ => OfflineRecognitionStatus.unavailable,
    };
  }

  @override
  Future<bool> prepareOfflineSupport(String locale) async =>
      await _methods.invokeMethod<bool>('prepareRecognition', {
        'locale': locale,
      }) ??
      false;

  @override
  Future<String> startSession(String sessionId) async {
    return await _methods.invokeMethod<String>('startSession', {
          'sessionId': sessionId,
        }) ??
        '';
  }

  @override
  Future<void> startListening(String locale, {bool useVosk = false}) async {
    await _methods.invokeMethod<void>('startTurn', {
      'locale': locale,
      'useVosk': useVosk,
    });
  }

  @override
  Future<String> stopListening() async =>
      await _methods.invokeMethod<String>('stopTurn') ?? '';

  @override
  Future<void> cancelListening() => _methods.invokeMethod<void>('cancelTurn');

  @override
  Future<String> endSession() async =>
      await _methods.invokeMethod<String>('endSession') ?? '';

  @override
  Future<void> dispose() async {
    await _nativeEvents.cancel();
    await _eventController.close();
  }
}
