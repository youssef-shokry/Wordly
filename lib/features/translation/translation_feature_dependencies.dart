import 'package:hive_ce/hive.dart';

import 'data/datasources/hive_conversation_data_source.dart';
import 'data/datasources/hive_favorites_datasource.dart';
import 'data/datasources/hive_translation_datasource.dart';
import 'data/datasources/mlkit_translation_datasource.dart';
import 'data/repositories/favorites_repository_impl.dart';
import 'data/repositories/hive_conversation_repository.dart';
import 'data/repositories/translation_preferences_repository_impl.dart';
import 'data/repositories/translation_model_repository_impl.dart';
import 'data/repositories/translation_repository_impl.dart';
import 'data/services/android_conversation_audio_service.dart';
import 'data/services/android_offline_speech_synthesis_service.dart';
import 'data/services/vosk_fallback_speech_recognition_service.dart';
import 'domain/entities/translation_model_status.dart';
import 'domain/services/conversation_services.dart';
import 'domain/usecases/favorites_use_cases.dart';
import 'domain/usecases/translation_use_cases.dart';
import 'presentation/cubit/conversation_cubit.dart';
import 'presentation/cubit/favorites_cubit.dart';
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

  final GetFavorites _getFavorites;
  final AddFavorite _addFavorite;
  final RemoveFavorite _removeFavorite;

  final ConversationRepository _conversationRepository;

  TranslationFeatureDependencies._(
    this._translateText,
    this._getModelStatus,
    this._downloadModels,
    this._getPreferences,
    this._savePreferences,
    this._getManagedModelStatuses,
    this._getFavorites,
    this._addFavorite,
    this._removeFavorite,
    this._conversationRepository,
  );

  /// Wires Hive and ML Kit implementations to the feature's domain operations.
  factory TranslationFeatureDependencies({
    required Box<dynamic> preferencesBox,
    required Box<dynamic> modelMetadataBox,
    required Box<dynamic> favoritesBox,
    required String? Function() currentUid,
    required Box<dynamic> conversationBox,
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

    final favoritesRepository = FavoritesRepositoryImpl(
      HiveFavoritesDataSource(favoritesBox, currentUid: currentUid),
    );

    final conversationRepository = HiveConversationRepository(
      dataSource: HiveConversationDataSource(conversationBox),
    );

    return TranslationFeatureDependencies._(
      TranslateText(translationRepository),
      GetTranslationModelStatus(modelRepository),
      DownloadTranslationModels(modelRepository),
      GetTranslationPreferences(preferencesRepository),
      SaveTranslationPreferences(preferencesRepository),
      GetManagedTranslationModelStatuses(modelRepository),
      GetFavorites(favoritesRepository),
      AddFavorite(favoritesRepository),
      RemoveFavorite(favoritesRepository),
      conversationRepository,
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

  /// Creates the Cubit responsible for starred translations.
  FavoritesCubit createFavoritesCubit() => FavoritesCubit(
    getFavorites: _getFavorites,
    addFavorite: _addFavorite,
    removeFavorite: _removeFavorite,
  );

  /// Loads model statuses used by the offline packs settings section.
  Future<List<TranslationModelStatus>> getManagedModelStatuses() =>
      _getManagedModelStatuses();

  /// Creates a session-scoped controller using the existing translation stack.
  ConversationCubit createConversationCubit() {
    final audio = AndroidConversationAudioService();

    return ConversationCubit(
      translateText: _translateText,
      getTranslationModelStatus: _getModelStatus,
      downloadTranslationModels: _downloadModels,
      getTranslationPreferences: _getPreferences,
      repository: _conversationRepository,
      speechRecognition: VoskFallbackSpeechRecognitionService(audio: audio),
      audioRecorder: audio,
      speechSynthesis: AndroidOfflineSpeechSynthesisService(),
    );
  }
}
