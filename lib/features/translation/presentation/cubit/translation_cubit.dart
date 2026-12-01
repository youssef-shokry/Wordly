import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_preferences.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../state/translation_state.dart';

class TranslationCubit extends Cubit<TranslationState> {
  final TranslateText translateTextUseCase;
  final GetTranslationModelStatus getModelStatus;
  final DownloadTranslationModels downloadModels;
  final GetTranslationPreferences getPreferences;
  final SaveTranslationPreferences savePreferences;
  int _modelStatusOperationId = 0;
  int _translationOperationId = 0;
  bool _translationInProgress = false;
  bool _downloadInProgress = false;
  Future<void>? _initialization;
  bool _initialized = false;
  Future<void> _preferencesWriteQueue = Future<void>.value();
  int _preferencesWriteId = 0;
  int _languagePreferenceRevision = 0;
  int _wifiPreferenceRevision = 0;

  TranslationCubit({
    required this.translateTextUseCase,
    required this.getModelStatus,
    required this.downloadModels,
    required this.getPreferences,
    required this.savePreferences,
  }) : super(const TranslationState());

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final languageRevision = _languagePreferenceRevision;
    final wifiRevision = _wifiPreferenceRevision;
    ++_modelStatusOperationId;
    emit(
      state.copyWith(
        phase: TranslationPhase.loadingPreferences,
        clearError: true,
      ),
    );
    try {
      final preferences = await getPreferences();
      if (isClosed) return;
      emit(
        state.copyWith(
          source: languageRevision == _languagePreferenceRevision
              ? preferences.source
              : state.source,
          target: languageRevision == _languagePreferenceRevision
              ? preferences.target
              : state.target,
          wifiOnly: wifiRevision == _wifiPreferenceRevision
              ? preferences.wifiOnly
              : state.wifiOnly,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          phase: TranslationPhase.error,
          errorMessage: 'Could not load translation preferences. Default languages are selected.',
        ),
      );
    }
    _initialized = true;
    await _checkPair(++_modelStatusOperationId);
  }

  bool _isModelStatusOperationCurrent(int operation) =>
      !isClosed && operation == _modelStatusOperationId;

  bool _isTranslationOperationCurrent(int operation) =>
      !isClosed && operation == _translationOperationId;

  TranslationPreferences _preferences({
    TranslationLanguage? source,
    TranslationLanguage? target,
  }) => TranslationPreferences(
    source: source ?? state.source,
    target: target ?? state.target,
    wifiOnly: state.wifiOnly,
  );

  Future<void> _persist(TranslationPreferences preferences) {
    final writeId = ++_preferencesWriteId;
    final shouldMergeAfterInitialization =
        !_initialized && _initialization != null;
    _preferencesWriteQueue = _preferencesWriteQueue.then((_) async {
      try {
        if (shouldMergeAfterInitialization) await _initialization;
        await savePreferences(
          shouldMergeAfterInitialization ? _preferences() : preferences,
        );
      } catch (_) {
        if (!isClosed && writeId == _preferencesWriteId) {
          emit(
            state.copyWith(
              errorMessage: 'Your translation preferences could not be saved.',
            ),
          );
        }
      }
    });
    return _preferencesWriteQueue;
  }

  void selectSourceLanguage(TranslationLanguage language) {
    if (language.code == state.target.code) {
      final oldSource = state.source;
      selectLanguagePair(source: state.target, target: oldSource);
      return;
    }
    selectLanguagePair(source: language, target: state.target);
  }

  void selectTargetLanguage(TranslationLanguage language) {
    if (language.code == state.source.code) {
      final oldTarget = state.target;
      selectLanguagePair(source: oldTarget, target: state.source);
      return;
    }
    selectLanguagePair(source: state.source, target: language);
  }

  void selectLanguagePair({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) {
    if (source.code == target.code) return;
    ++_languagePreferenceRevision;
    final operation = ++_modelStatusOperationId;
    ++_translationOperationId;
    emit(
      state.copyWith(
        source: source,
        target: target,
        phase: _downloadInProgress
            ? TranslationPhase.downloadingModels
            : TranslationPhase.checkingModels,
        clearTranslatedText: true,
        clearError: true,
      ),
    );
    _persist(_preferences(source: source, target: target));
    _checkPair(operation);
  }

  Future<void> swapLanguages() async =>
      selectLanguagePair(source: state.target, target: state.source);

  void setWifiOnly(bool value) {
    ++_wifiPreferenceRevision;
    emit(state.copyWith(wifiOnly: value));
    _persist(_preferences());
  }

  void onInputChanged(String text) {
    ++_translationOperationId;
    emit(
      state.copyWith(
        inputText: text,
        phase: _downloadInProgress
            ? TranslationPhase.downloadingModels
            : _translationInProgress &&
                  state.phase == TranslationPhase.translating
            ? TranslationPhase.translating
            : state.modelStatuses.isEmpty
            ? TranslationPhase.initial
            : (state.missingModels.isEmpty
                  ? TranslationPhase.ready
                  : TranslationPhase.modelsMissing),
        clearTranslatedText: true,
        clearError: true,
      ),
    );
  }

  Future<void> _checkPair(int operation, {bool refresh = false}) async {
    if (!_isModelStatusOperationCurrent(operation)) return;
    if (!refresh && !_downloadInProgress) {
      emit(state.copyWith(phase: TranslationPhase.checkingModels));
    }
    try {
      final statuses = await getModelStatus([state.source, state.target]);
      if (!_isModelStatusOperationCurrent(operation)) return;
      final missing = statuses
          .where((status) => !status.isDownloaded)
          .map((status) => status.language)
          .toList(growable: false);
      emit(
        state.copyWith(
          phase: _downloadInProgress
              ? TranslationPhase.downloadingModels
              : missing.isNotEmpty
              ? TranslationPhase.modelsMissing
              : (state.translatedText == null
                    ? TranslationPhase.ready
                    : TranslationPhase.success),
          modelStatuses: statuses,
          missingModels: missing,
          clearError: true,
        ),
      );
    } catch (_) {
      if (!_isModelStatusOperationCurrent(operation)) return;
      emit(
        state.copyWith(
          phase: TranslationPhase.error,
          errorMessage: 'Could not check language models. Check your connection and retry.',
        ),
      );
    }
  }

  Future<void> checkRequiredModels() async {
    final operation = ++_modelStatusOperationId;
    await _checkPair(operation);
  }

  Future<void> refreshModelStatus() async {
    final operation = ++_modelStatusOperationId;
    await _checkPair(operation, refresh: true);
  }

  Future<void> downloadMissingModels() async {
    if (_downloadInProgress || state.missingModels.isEmpty || isClosed) return;
    final languages = List<TranslationLanguage>.unmodifiable(
      state.missingModels,
    );
    _downloadInProgress = true;
    String? downloadError;
    try {
      try {
        emit(
          state.copyWith(
            phase: TranslationPhase.downloadingModels,
            clearError: true,
          ),
        );
        await downloadModels(languages, wifiOnly: state.wifiOnly);
      } catch (_) {
        downloadError = 'Could not download the language model. Internet is required for the first download; please retry.';
      }
      if (!isClosed) {
        await _refreshModelsAfterDownload(errorMessage: downloadError);
      }
    } finally {
      _downloadInProgress = false;
    }
  }

  Future<void> _refreshModelsAfterDownload({String? errorMessage}) async {
    while (!isClosed) {
      final operation = _modelStatusOperationId;
      final source = state.source;
      final target = state.target;
      try {
        final statuses = await getModelStatus([source, target]);
        if (!_isModelStatusOperationCurrent(operation)) continue;
        final missing = statuses
            .where((status) => !status.isDownloaded)
            .map((status) => status.language)
            .toList(growable: false);
        emit(
          state.copyWith(
            phase: errorMessage != null
                ? TranslationPhase.error
                : missing.isEmpty
                ? TranslationPhase.ready
                : TranslationPhase.modelsMissing,
            modelStatuses: statuses,
            missingModels: missing,
            errorMessage:
                errorMessage ??
                (missing.isEmpty
                    ? null
                    : 'Some language models are still missing. Please retry.'),
            clearError: errorMessage == null && missing.isEmpty,
          ),
        );
        return;
      } catch (_) {
        if (!_isModelStatusOperationCurrent(operation)) continue;
        emit(
          state.copyWith(
            phase: TranslationPhase.error,
            errorMessage: errorMessage ?? 'Could not verify language model availability. Retry the check.',
          ),
        );
        return;
      }
    }
  }

  Future<void> translateText() async {
    if (_translationInProgress ||
        _downloadInProgress ||
        state.inputText.trim().isEmpty) {
      return;
    }
    _translationInProgress = true;
    final operation = ++_translationOperationId;
    final source = state.source;
    final target = state.target;
    final text = state.inputText;
    emit(
      state.copyWith(phase: TranslationPhase.checkingModels, clearError: true),
    );
    try {
      final statuses = await getModelStatus([source, target]);
      if (!_isTranslationOperationCurrent(operation)) return;
      final missing = statuses
          .where((status) => !status.isDownloaded)
          .map((status) => status.language)
          .toList(growable: false);
      if (missing.isNotEmpty) {
        emit(
          state.copyWith(
            phase: TranslationPhase.modelsMissing,
            modelStatuses: statuses,
            missingModels: missing,
            clearTranslatedText: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          phase: TranslationPhase.translating,
          modelStatuses: statuses,
          missingModels: const [],
        ),
      );
      final result = await translateTextUseCase(
        source: source,
        target: target,
        text: text,
      );
      if (!_isTranslationOperationCurrent(operation)) return;
      emit(
        state.copyWith(
          phase: TranslationPhase.success,
          translatedText: result,
          clearError: true,
        ),
      );
    } catch (error) {
      if (!_isTranslationOperationCurrent(operation)) return;
      assert(() {
        debugPrint(
          'Text translation failed during ${state.phase.name}: '
          '${error.runtimeType}: $error',
        );
        return true;
      }());
      final message = error is TranslationFailure
          ? error.message
          : 'Translation failed. Please try again.';
      emit(
        state.copyWith(phase: TranslationPhase.error, errorMessage: message),
      );
    } finally {
      _translationInProgress = false;
      if (!isClosed &&
          operation != _translationOperationId &&
          state.phase == TranslationPhase.translating) {
        emit(
          state.copyWith(
            phase: state.missingModels.isEmpty
                ? TranslationPhase.ready
                : TranslationPhase.modelsMissing,
          ),
        );
      }
    }
  }

  void clearTranslation() {
    ++_translationOperationId;
    emit(
      state.copyWith(
        phase: _downloadInProgress
            ? TranslationPhase.downloadingModels
            : state.missingModels.isEmpty
            ? TranslationPhase.ready
            : TranslationPhase.modelsMissing,
        clearTranslatedText: true,
        clearError: true,
      ),
    );
  }
}
