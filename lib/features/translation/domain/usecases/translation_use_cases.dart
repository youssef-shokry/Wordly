import '../entities/translation_language.dart';
import '../entities/translation_model_status.dart';
import '../entities/translation_preferences.dart';
import '../repositories/translation_preferences_repository.dart';
import '../repositories/translation_repository.dart';

class GetTranslationModelStatus {
  final TranslationRepository repository;
  const GetTranslationModelStatus(this.repository);
  Future<List<TranslationModelStatus>> call(
    Iterable<TranslationLanguage> languages,
  ) => repository.getModelStatuses(languages);
}

class GetManagedTranslationModelStatuses {
  final TranslationRepository repository;
  const GetManagedTranslationModelStatuses(this.repository);
  Future<List<TranslationModelStatus>> call() =>
      repository.getManagedModelStatuses();
}

class DownloadTranslationModels {
  final TranslationRepository repository;
  const DownloadTranslationModels(this.repository);
  Future<List<TranslationModelStatus>> call(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  }) => repository.downloadModels(languages, wifiOnly: wifiOnly);
}

class TranslateText {
  final TranslationRepository repository;
  const TranslateText(this.repository);
  Future<String> call({
    required TranslationLanguage source,
    required TranslationLanguage target,
    required String text,
  }) async {
    if (text.trim().isEmpty) {
      throw const TranslationFailure('Enter text to translate.');
    }
    if (source.code == target.code) {
      throw const TranslationFailure('Choose two different languages.');
    }
    if (TranslationLanguage.fromCode(source.code) == null ||
        TranslationLanguage.fromCode(target.code) == null) {
      throw const TranslationFailure('The selected language is not supported.');
    }
    return repository.translate(source: source, target: target, text: text);
  }
}

class GetTranslationPreferences {
  final TranslationPreferencesRepository repository;
  const GetTranslationPreferences(this.repository);
  Future<TranslationPreferences> call() => repository.getPreferences();
}

class SaveTranslationPreferences {
  final TranslationPreferencesRepository repository;
  const SaveTranslationPreferences(this.repository);
  Future<void> call(TranslationPreferences preferences) =>
      repository.savePreferences(preferences);
}

class TranslationFailure implements Exception {
  final String message;
  const TranslationFailure(this.message);
  @override
  String toString() => message;
}
