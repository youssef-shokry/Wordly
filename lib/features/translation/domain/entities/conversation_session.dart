/// One local speech-to-speech conversation and its original-only audio file.
class ConversationSession {
  final String id;
  final String sourceLanguageCode;
  final String targetLanguageCode;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? originalAudioPath;

  const ConversationSession({
    required this.id,
    required this.sourceLanguageCode,
    required this.targetLanguageCode,
    required this.startedAt,
    this.endedAt,
    this.originalAudioPath,
  });

  ConversationSession copyWith({
    DateTime? endedAt,
    String? originalAudioPath,
  }) => ConversationSession(
    id: id,
    sourceLanguageCode: sourceLanguageCode,
    targetLanguageCode: targetLanguageCode,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    originalAudioPath: originalAudioPath ?? this.originalAudioPath,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'sourceLanguageCode': sourceLanguageCode,
    'targetLanguageCode': targetLanguageCode,
    'startedAt': startedAt.toUtc().millisecondsSinceEpoch,
    'endedAt': endedAt?.toUtc().millisecondsSinceEpoch,
    'originalAudioPath': originalAudioPath,
  };
}
