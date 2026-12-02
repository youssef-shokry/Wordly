import 'translation_language.dart';

/// Stores whether a language model is ready and when it was checked/downloaded.
class TranslationModelStatus {
  final TranslationLanguage language;
  final bool isDownloaded;
  final DateTime checkedAt;
  final DateTime? downloadedAt;

  const TranslationModelStatus({
    required this.language,
    required this.isDownloaded,
    required this.checkedAt,
    this.downloadedAt,
  });
}
