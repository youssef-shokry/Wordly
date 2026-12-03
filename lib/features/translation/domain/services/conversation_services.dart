import '../entities/conversation_session.dart';
import '../entities/conversation_turn.dart';

import 'dart:typed_data';

enum OfflineRecognitionStatus {
  available,
  downloadable,
  downloading,
  unavailable,
}

class SpeechRecognitionEvent {
  final String type;
  final String text;
  final double audioLevel;
  final String? message;
  final Uint8List? pcmChunk;

  const SpeechRecognitionEvent({
    required this.type,
    this.text = '',
    this.audioLevel = 0,
    this.message,
    this.pcmChunk,
  });
}

/// On-device speech-to-text operations and its interim recognition events.
abstract interface class SpeechRecognitionService {
  Stream<SpeechRecognitionEvent> get events;
  Future<bool> requestMicrophonePermission();
  Future<OfflineRecognitionStatus> checkOfflineSupport(String locale);
  Future<bool> prepareOfflineSupport(String locale);
  Future<void> startListening(String locale);
  Future<String> stopListening();
  Future<void> cancelListening();
  Future<void> dispose();
}

/// Stores one session recording containing original microphone audio only.
abstract interface class SessionAudioRecorder {
  Future<String> startSession(String sessionId);
  Future<String> endSession();
}

/// Offline voice readiness and playback for the translated side of a turn.
abstract interface class SpeechSynthesisService {
  Future<bool> prepareOfflineVoice(String languageCode);
  Future<void> speakOffline({
    required String text,
    required String languageCode,
  });
  Future<void> stop();
  Future<void> dispose();
}

/// Local persistence boundary for finalized conversation data.
abstract interface class ConversationRepository {
  Future<void> startSession(ConversationSession session);
  Future<void> saveTurn(String sessionId, ConversationTurn turn);
  Future<void> endSession(ConversationSession session);
}
