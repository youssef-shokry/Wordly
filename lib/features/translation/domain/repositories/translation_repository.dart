import '../entities/translation_language.dart';
import '../entities/translation_model_status.dart';

abstract interface class TranslationRepository {
  Future<List<TranslationModelStatus>> getModelStatuses(
    Iterable<TranslationLanguage> languages,
  );
  Future<List<TranslationModelStatus>> getManagedModelStatuses();
  Future<List<TranslationModelStatus>> downloadModels(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  });
  Future<String> translate({
    required TranslationLanguage source,
    required TranslationLanguage target,
    required String text,
  });
}
