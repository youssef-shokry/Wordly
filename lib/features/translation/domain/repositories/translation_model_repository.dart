import '../entities/translation_language.dart';
import '../entities/translation_model_status.dart';

/// Defines model status and download operations for the translation domain.
abstract interface class TranslationModelRepository {
  Future<List<TranslationModelStatus>> getStatuses(
    Iterable<TranslationLanguage> languages,
  );

  Future<List<TranslationModelStatus>> getManagedStatuses();

  Future<List<TranslationModelStatus>> download(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  });
}
