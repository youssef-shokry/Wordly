import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../state/translation_state.dart';

/// Owns the text entry and result of one translation request.
class TranslationCubit extends Cubit<TranslationState> {
  final TranslateText translateTextUseCase;
  int _requestVersion = 0;

  TranslationCubit({required this.translateTextUseCase})
    : super(const TranslationState());

  /// Stores edited text and invalidates any result for the previous input.
  void onInputChanged(String text) {
    _requestVersion++;
    emit(
      state.copyWith(
        inputText: text,
        phase: TranslationPhase.initial,
        clearTranslatedText: true,
        clearError: true,
      ),
    );
  }

  /// Runs one translation request and ignores results made stale by new input.
  Future<void> translateText({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) async {
    if (state.inputText.trim().isEmpty ||
        state.phase == TranslationPhase.translating) {
      return;
    }
    final version = ++_requestVersion;
    final text = state.inputText;
    emit(
      state.copyWith(
        phase: TranslationPhase.translating,
        clearTranslatedText: true,
        clearError: true,
      ),
    );
    try {
      final result = await translateTextUseCase(
        source: source,
        target: target,
        text: text,
      );
      if (isClosed || version != _requestVersion) return;
      emit(
        state.copyWith(phase: TranslationPhase.success, translatedText: result),
      );
    } catch (error) {
      if (isClosed || version != _requestVersion) return;
      emit(
        state.copyWith(
          phase: TranslationPhase.error,
          errorMessage: error is TranslationFailure
              ? error.message
              : 'Translation failed. Please try again.',
        ),
      );
    }
  }

  /// Clears the current result and invalidates any pending request.
  void clearTranslation() {
    _requestVersion++;
    emit(
      state.copyWith(
        phase: TranslationPhase.initial,
        clearTranslatedText: true,
        clearError: true,
      ),
    );
  }
}
