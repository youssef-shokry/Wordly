/// Describes the current text translation request status.
enum TranslationPhase { initial, translating, success, error }

/// Holds the text input, result, and error for the active translation request.
class TranslationState {
  final TranslationPhase phase;
  final String inputText;
  final String? translatedText;
  final String? errorMessage;

  const TranslationState({
    this.phase = TranslationPhase.initial,
    this.inputText = '',
    this.translatedText,
    this.errorMessage,
  });

  /// Creates an updated state while allowing nullable fields to be cleared.
  TranslationState copyWith({
    TranslationPhase? phase,
    String? inputText,
    String? translatedText,
    bool clearTranslatedText = false,
    String? errorMessage,
    bool clearError = false,
  }) => TranslationState(
    phase: phase ?? this.phase,
    inputText: inputText ?? this.inputText,
    translatedText: clearTranslatedText
        ? null
        : translatedText ?? this.translatedText,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
