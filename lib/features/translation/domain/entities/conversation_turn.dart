/// Identifies the participant whose original speech created a turn.
enum ConversationSpeaker { speakerA, speakerB }

extension ConversationSpeakerLabel on ConversationSpeaker {
  String get label =>
      this == ConversationSpeaker.speakerA ? 'Speaker A' : 'Speaker B';

  ConversationSpeaker get next => this == ConversationSpeaker.speakerA
      ? ConversationSpeaker.speakerB
      : ConversationSpeaker.speakerA;
}

/// A finalized original transcript and its on-device translation.
class ConversationTurn {
  final String id;
  final int sequence;
  final ConversationSpeaker speaker;
  final String sourceLanguageCode;
  final String targetLanguageCode;
  final String originalText;
  final String translatedText;
  final DateTime createdAt;
  final String status;

  const ConversationTurn({
    required this.id,
    required this.sequence,
    required this.speaker,
    required this.sourceLanguageCode,
    required this.targetLanguageCode,
    required this.originalText,
    required this.translatedText,
    required this.createdAt,
    this.status = 'complete',
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'sequence': sequence,
    'speaker': speaker.name,
    'sourceLanguageCode': sourceLanguageCode,
    'targetLanguageCode': targetLanguageCode,
    'originalText': originalText,
    'translatedText': translatedText,
    'createdAt': createdAt.toUtc().millisecondsSinceEpoch,
    'status': status,
  };
}
