import '../entities/translation_language.dart';
import '../entities/translation_model_status.dart';
import '../entities/translation_preferences.dart';
import '../repositories/translation_preferences_repository.dart';
import '../repositories/translation_model_repository.dart';
import '../repositories/translation_repository.dart';

/// Returns the latest status for the requested translation models.
class GetTranslationModelStatus {
  final TranslationModelRepository repository;
  const GetTranslationModelStatus(this.repository);
  Future<List<TranslationModelStatus>> call(
    Iterable<TranslationLanguage> languages,
  ) => repository.getStatuses(languages);
}

/// Returns refreshed statuses for models already tracked on this device.
class GetManagedTranslationModelStatuses {
  final TranslationModelRepository repository;
  const GetManagedTranslationModelStatuses(this.repository);
  Future<List<TranslationModelStatus>> call() =>
      repository.getManagedStatuses();
}

/// Downloads the requested translation models using the selected network rule.
class DownloadTranslationModels {
  final TranslationModelRepository repository;
  const DownloadTranslationModels(this.repository);
  Future<List<TranslationModelStatus>> call(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  }) => repository.download(languages, wifiOnly: wifiOnly);
}

/// Validates a translation request before delegating it to the repository.
class TranslateText {
  final TranslationRepository repository;
  const TranslateText(this.repository);

  /// Rejects empty, identical, or unsupported languages before translation.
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

/// Loads the user's saved translation preferences.
class GetTranslationPreferences {
  final TranslationPreferencesRepository repository;
  const GetTranslationPreferences(this.repository);
  Future<TranslationPreferences> call() => repository.getPreferences();
}

/// Persists the user's selected translation preferences.
class SaveTranslationPreferences {
  final TranslationPreferencesRepository repository;
  const SaveTranslationPreferences(this.repository);
  Future<void> call(TranslationPreferences preferences) =>
      repository.savePreferences(preferences);
}

/// Represents a translation error that can be shown directly to the user.
class TranslationFailure implements Exception {
  final String message;
  const TranslationFailure(this.message);
  @override
  String toString() => message;
}
