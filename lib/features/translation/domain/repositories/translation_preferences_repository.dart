import '../entities/translation_preferences.dart';

abstract interface class TranslationPreferencesRepository {
  Future<TranslationPreferences> getPreferences();
  Future<void> savePreferences(TranslationPreferences preferences);
}
