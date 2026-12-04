import 'conversation_session.dart';
import 'conversation_turn.dart';

/// Presentation phases for preparation, capture, translation, and playback.
enum ConversationPhase {
  checkingOfflineSupport,
  preparingOfflineSupport,
  listening,
  finalizingTurn,
  translating,
  speakingTranslation,
  pausedReady,
  ending,
  ended,
  error,
}

/// Current state of the conversation session shown by the session screen.
class ConversationState {
  final ConversationPhase phase;
  final ConversationSpeaker activeSpeaker;
  final String interimText;
  final double audioLevel;
  final String statusMessage;
  final String? errorMessage;
  final ConversationSession? session;
  final List<ConversationTurn> turns;

  const ConversationState({
    this.phase = ConversationPhase.checkingOfflineSupport,
    this.activeSpeaker = ConversationSpeaker.speakerA,
    this.interimText = '',
    this.audioLevel = 0,
    this.statusMessage = 'Checking offline support…',
    this.errorMessage,
    this.session,
    this.turns = const [],
  });

  ConversationState copyWith({
    ConversationPhase? phase,
    ConversationSpeaker? activeSpeaker,
    String? interimText,
    double? audioLevel,
    String? statusMessage,
    String? errorMessage,
    bool clearError = false,
    ConversationSession? session,
    List<ConversationTurn>? turns,
  }) => ConversationState(
    phase: phase ?? this.phase,
    activeSpeaker: activeSpeaker ?? this.activeSpeaker,
    interimText: interimText ?? this.interimText,
    audioLevel: audioLevel ?? this.audioLevel,
    statusMessage: statusMessage ?? this.statusMessage,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    session: session ?? this.session,
    turns: turns ?? this.turns,
  );
}
