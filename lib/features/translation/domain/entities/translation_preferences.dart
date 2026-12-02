import 'translation_language.dart';

/// Stores the selected translation pair and model-download network preference.
class TranslationPreferences {
  final TranslationLanguage source;
  final TranslationLanguage target;
  final bool wifiOnly;

  const TranslationPreferences({
    required this.source,
    required this.target,
    this.wifiOnly = true,
  });

  static const defaults = TranslationPreferences(
    source: TranslationLanguage(code: 'en', name: 'English (US)'),
    target: TranslationLanguage(
      code: 'ar',
      name: 'Arabic',
      nativeName: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
    ),
  );
}
