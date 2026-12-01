import '../../domain/entities/translation_preferences.dart';
import '../../domain/repositories/translation_preferences_repository.dart';
import '../datasources/hive_translation_datasource.dart';

class TranslationPreferencesRepositoryImpl
    implements TranslationPreferencesRepository {
  final HiveTranslationDataSource dataSource;
  const TranslationPreferencesRepositoryImpl(this.dataSource);
  @override
  Future<TranslationPreferences> getPreferences() =>
      dataSource.getPreferences();
  @override
  Future<void> savePreferences(TranslationPreferences preferences) =>
      dataSource.savePreferences(preferences);
}
