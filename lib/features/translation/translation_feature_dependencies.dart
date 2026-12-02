import 'package:hive_ce/hive.dart';

import 'data/datasources/hive_translation_datasource.dart';
import 'data/datasources/mlkit_translation_datasource.dart';
import 'data/repositories/translation_preferences_repository_impl.dart';
import 'data/repositories/translation_model_repository_impl.dart';
import 'data/repositories/translation_repository_impl.dart';
import 'domain/entities/translation_model_status.dart';
import 'domain/usecases/translation_use_cases.dart';
import 'presentation/cubit/translation_cubit.dart';
import 'presentation/cubit/translation_models_cubit.dart';
import 'presentation/cubit/translation_preferences_cubit.dart';

/// Builds and exposes the repositories and use cases used by translation UI.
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

  /// Wires Hive and ML Kit implementations to the feature's domain operations.
  factory TranslationFeatureDependencies({
    required Box<dynamic> preferencesBox,
    required Box<dynamic> modelMetadataBox,
    MlKitTranslationClient? mlKitClient,
  }) {
    final hive = HiveTranslationDataSource(
      preferencesBox: preferencesBox,
      modelMetadataBox: modelMetadataBox,
    );
    final mlKit = MlKitTranslationDataSource(
      mlKitClient ?? GoogleMlKitTranslationClient(),
    );
    final translationRepository = TranslationRepositoryImpl(mlKit: mlKit);
    final modelRepository = TranslationModelRepositoryImpl(
      mlKit: mlKit,
      metadata: hive,
    );
    final preferencesRepository = TranslationPreferencesRepositoryImpl(hive);
    return TranslationFeatureDependencies._(
      TranslateText(translationRepository),
      GetTranslationModelStatus(modelRepository),
      DownloadTranslationModels(modelRepository),
      GetTranslationPreferences(preferencesRepository),
      SaveTranslationPreferences(preferencesRepository),
      GetManagedTranslationModelStatuses(modelRepository),
    );
  }

  /// Creates the Cubit responsible for text input and translation results.
  TranslationCubit createTranslationCubit() =>
      TranslationCubit(translateTextUseCase: _translateText);

  /// Creates the Cubit responsible for translation model status and downloads.
  TranslationModelsCubit createModelsCubit() => TranslationModelsCubit(
    getModelStatus: _getModelStatus,
    downloadModels: _downloadModels,
  );

  /// Creates the Cubit responsible for saved language and network preferences.
  TranslationPreferencesCubit createPreferencesCubit() =>
      TranslationPreferencesCubit(
        getPreferences: _getPreferences,
        savePreferences: _savePreferences,
      );

  /// Loads model statuses used by the offline packs settings section.
  Future<List<TranslationModelStatus>> getManagedModelStatuses() =>
      _getManagedModelStatuses();
}
