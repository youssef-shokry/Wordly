import '../../domain/entities/translation_language.dart';

/// Holds the selected translation pair and model download preference.
class TranslationPreferencesState {
  final TranslationLanguage source;
  final TranslationLanguage target;
  final bool wifiOnly;
  final String? errorMessage;

  const TranslationPreferencesState({
    this.source = const TranslationLanguage(code: 'en', name: 'English (US)'),
    this.target = const TranslationLanguage(
      code: 'ar',
      name: 'Arabic',
      nativeName: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
    ),
    this.wifiOnly = true,
    this.errorMessage,
  });

  /// Creates an updated preference state and can explicitly clear its error.
  TranslationPreferencesState copyWith({
    TranslationLanguage? source,
    TranslationLanguage? target,
    bool? wifiOnly,
    String? errorMessage,
    bool clearError = false,
  }) => TranslationPreferencesState(
    source: source ?? this.source,
    target: target ?? this.target,
    wifiOnly: wifiOnly ?? this.wifiOnly,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
