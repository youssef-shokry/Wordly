import '../entities/translation_preferences.dart';

/// Defines persistence operations for translation preferences.
abstract interface class TranslationPreferencesRepository {
  Future<TranslationPreferences> getPreferences();
  Future<void> savePreferences(TranslationPreferences preferences);
}
