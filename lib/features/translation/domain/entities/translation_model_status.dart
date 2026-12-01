import 'translation_language.dart';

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
