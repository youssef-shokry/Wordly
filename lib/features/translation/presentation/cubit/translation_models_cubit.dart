import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../state/translation_models_state.dart';

/// Owns required model checks and downloads for the currently selected pair.
class TranslationModelsCubit extends Cubit<TranslationModelsState> {
  final GetTranslationModelStatus getModelStatus;
  final DownloadTranslationModels downloadModels;
  List<TranslationLanguage> _requestedLanguages = const [];
  bool _isDownloading = false;

  TranslationModelsCubit({
    required this.getModelStatus,
    required this.downloadModels,
  }) : super(const TranslationModelsState());

  /// Builds a stable key used to reject status checks for an old language pair.
  String _pairKey(Iterable<TranslationLanguage> languages) =>
      languages.map((language) => language.code).join(':');

  /// Checks model availability and updates state only for the current pair.
  Future<void> check(Iterable<TranslationLanguage> languages) async {
    final pair = List<TranslationLanguage>.unmodifiable(languages);
    final key = _pairKey(pair);
    _requestedLanguages = pair;
    if (!_isDownloading) {
      emit(
        state.copyWith(
          phase: TranslationModelsPhase.checking,
          languages: pair,
          clearError: true,
        ),
      );
    }
    try {
      final statuses = await getModelStatus(pair);
      if (isClosed || key != _pairKey(_requestedLanguages)) return;
      final missing = statuses
          .where((status) => !status.isDownloaded)
          .map((status) => status.language)
          .toList(growable: false);
      emit(
        state.copyWith(
          phase: _isDownloading
              ? TranslationModelsPhase.downloading
              : missing.isEmpty
              ? TranslationModelsPhase.ready
              : TranslationModelsPhase.missing,
          languages: pair,
          statuses: statuses,
          missing: missing,
          clearError: true,
        ),
      );
    } catch (_) {
      if (isClosed || key != _pairKey(_requestedLanguages)) return;
      emit(
        state.copyWith(
          phase: TranslationModelsPhase.error,
          languages: pair,
          errorMessage: 'Could not check language models. Check your connection and retry.',
        ),
      );
    }
  }

  /// Downloads missing models once and refreshes statuses for the active pair.
  Future<void> downloadMissing({required bool wifiOnly}) async {
    if (_isDownloading || state.missing.isEmpty || isClosed) return;
    final toDownload = List<TranslationLanguage>.unmodifiable(state.missing);
    final pairAtStart = _requestedLanguages;
    _isDownloading = true;
    emit(
      state.copyWith(
        phase: TranslationModelsPhase.downloading,
        clearError: true,
      ),
    );
    try {
      final statuses = await downloadModels(toDownload, wifiOnly: wifiOnly);
      _isDownloading = false;
      if (_pairKey(pairAtStart) != _pairKey(_requestedLanguages)) {
        await check(_requestedLanguages);
        return;
      }
      final missing = statuses
          .where((status) => !status.isDownloaded)
          .map((status) => status.language)
          .toList(growable: false);
      emit(
        state.copyWith(
          phase: missing.isEmpty
              ? TranslationModelsPhase.ready
              : TranslationModelsPhase.missing,
          languages: _requestedLanguages,
          statuses: statuses,
          missing: missing,
          clearError: true,
        ),
      );
    } catch (_) {
      _isDownloading = false;
      if (!isClosed) {
        emit(
          state.copyWith(
            phase: TranslationModelsPhase.error,
            errorMessage: 'Could not download the language models. Internet is required for the first download; please retry.',
          ),
        );
        await check(_requestedLanguages);
      }
    }
  }
}
