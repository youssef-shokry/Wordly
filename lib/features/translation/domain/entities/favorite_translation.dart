/// A translation the user starred so it can be found again later.
class FavoriteTranslation {
  final String id;
  final String sourceCode;
  final String targetCode;
  final String sourceText;
  final String translatedText;
  final DateTime savedAt;

  const FavoriteTranslation({
    required this.id,
    required this.sourceCode,
    required this.targetCode,
    required this.sourceText,
    required this.translatedText,
    required this.savedAt,
  });

  /// Builds the stable id for a translation so starring it twice is a no-op.
  static String buildId({
    required String sourceCode,
    required String targetCode,
    required String sourceText,
  }) => '$sourceCode>$targetCode|${sourceText.trim()}';

  /// Creates a favorite from a finished translation, stamped with [savedAt].
  factory FavoriteTranslation.create({
    required String sourceCode,
    required String targetCode,
    required String sourceText,
    required String translatedText,
    DateTime? savedAt,
  }) => FavoriteTranslation(
    id: buildId(
      sourceCode: sourceCode,
      targetCode: targetCode,
      sourceText: sourceText,
    ),
    sourceCode: sourceCode,
    targetCode: targetCode,
    sourceText: sourceText.trim(),
    translatedText: translatedText,
    savedAt: savedAt ?? DateTime.now(),
  );
}
