import 'package:hive_ce/hive.dart';

import 'data/datasources/hive_translation_datasource.dart';
import 'data/datasources/mlkit_translation_datasource.dart';
import 'data/repositories/translation_preferences_repository_impl.dart';
import 'data/repositories/translation_repository_impl.dart';
import 'domain/entities/translation_model_status.dart';
import 'domain/usecases/translation_use_cases.dart';
import 'presentation/cubit/translation_cubit.dart';

class TranslationFeatureDependencies {
  final TranslateText _translateText;
  final GetTranslationModelStatus _getModelStatus;
  final DownloadTranslationModels _downloadModels;
  final GetTranslationPreferences _getPreferences;
  final SaveTranslationPreferences _savePreferences;
  final GetManagedTranslationModelStatuses _getManagedModelStatuses;

  TranslationFeatureDependencies._(
    this._translateText,
    this._getModelStatus,
    this._downloadModels,
    this._getPreferences,
    this._savePreferences,
    this._getManagedModelStatuses,
  );

  factory TranslationFeatureDependencies({
    required Box<dynamic> preferencesBox,
    required Box<dynamic> modelMetadataBox,
    MlKitTranslationClient? mlKitClient,
  }) {
    final hive = HiveTranslationDataSource(
      preferencesBox: preferencesBox,
      modelMetadataBox: modelMetadataBox,
    );
    final repository = TranslationRepositoryImpl(
      mlKit: MlKitTranslationDataSource(
        mlKitClient ?? GoogleMlKitTranslationClient(),
      ),
      hive: hive,
    );
    final preferencesRepository = TranslationPreferencesRepositoryImpl(hive);
    return TranslationFeatureDependencies._(
      TranslateText(repository),
      GetTranslationModelStatus(repository),
      DownloadTranslationModels(repository),
      GetTranslationPreferences(preferencesRepository),
      SaveTranslationPreferences(preferencesRepository),
      GetManagedTranslationModelStatuses(repository),
    );
  }

  TranslationCubit createCubit() => TranslationCubit(
    translateTextUseCase: _translateText,
    getModelStatus: _getModelStatus,
    downloadModels: _downloadModels,
    getPreferences: _getPreferences,
    savePreferences: _savePreferences,
  );

  Future<List<TranslationModelStatus>> getManagedModelStatuses() =>
      _getManagedModelStatuses();
}
