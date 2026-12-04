/// Describes a language supported by on-device text translation.
class TranslationLanguage {
  final String code;
  final String name;
  final String? nativeName;

  /// Locale tags used by the on-device speech recognition service.
  String get recognitionLocale => switch (code) {
    'ar' => 'ar-SA',
    'da' => 'da-DK',
    'de' => 'de-DE',
    'en' => 'en-US',
    'es' => 'es-ES',
    'fr' => 'fr-FR',
    'hi' => 'hi-IN',
    'id' => 'id-ID',
    'it' => 'it-IT',
    'ja' => 'ja-JP',
    'ko' => 'ko-KR',
    'nl' => 'nl-NL',
    'no' => 'nb-NO',
    'pl' => 'pl-PL',
    'pt' => 'pt-BR',
    'ru' => 'ru-RU',
    'sv' => 'sv-SE',
    'th' => 'th-TH',
    'tr' => 'tr-TR',
    'vi' => 'vi-VN',
    _ => code,
  };

  /// Whether this language is normally written right-to-left.
  bool get isRtl => const {'ar', 'fa', 'he', 'ur'}.contains(code);

  const TranslationLanguage({
    required this.code,
    required this.name,
    this.nativeName,
  });


  static const supported = <TranslationLanguage>[
    TranslationLanguage(code: 'af', name: 'Afrikaans'),
    TranslationLanguage(code: 'sq', name: 'Albanian'),
    TranslationLanguage(
      code: 'ar',
      name: 'Arabic',
      nativeName: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
    ),
    TranslationLanguage(code: 'be', name: 'Belarusian'),
    TranslationLanguage(code: 'bn', name: 'Bengali'),
    TranslationLanguage(code: 'bg', name: 'Bulgarian'),
    TranslationLanguage(code: 'ca', name: 'Catalan'),
    TranslationLanguage(code: 'zh', name: 'Chinese'),
    TranslationLanguage(code: 'hr', name: 'Croatian'),
    TranslationLanguage(code: 'cs', name: 'Czech'),
    TranslationLanguage(code: 'da', name: 'Danish'),
    TranslationLanguage(code: 'nl', name: 'Dutch'),
    TranslationLanguage(code: 'en', name: 'English (US)'),
    TranslationLanguage(code: 'eo', name: 'Esperanto'),
    TranslationLanguage(code: 'et', name: 'Estonian'),
    TranslationLanguage(code: 'fi', name: 'Finnish'),
    TranslationLanguage(code: 'fr', name: 'French'),
    TranslationLanguage(code: 'gl', name: 'Galician'),
    TranslationLanguage(code: 'ka', name: 'Georgian'),
    TranslationLanguage(code: 'de', name: 'German'),
    TranslationLanguage(code: 'el', name: 'Greek'),
    TranslationLanguage(code: 'gu', name: 'Gujarati'),
    TranslationLanguage(code: 'ht', name: 'Haitian Creole'),
    TranslationLanguage(code: 'he', name: 'Hebrew'),
    TranslationLanguage(code: 'hi', name: 'Hindi'),
    TranslationLanguage(code: 'hu', name: 'Hungarian'),
    TranslationLanguage(code: 'is', name: 'Icelandic'),
    TranslationLanguage(code: 'id', name: 'Indonesian'),
    TranslationLanguage(code: 'ga', name: 'Irish'),
    TranslationLanguage(code: 'it', name: 'Italian'),
    TranslationLanguage(code: 'ja', name: 'Japanese'),
    TranslationLanguage(code: 'kn', name: 'Kannada'),
    TranslationLanguage(code: 'ko', name: 'Korean'),
    TranslationLanguage(code: 'lv', name: 'Latvian'),
    TranslationLanguage(code: 'lt', name: 'Lithuanian'),
    TranslationLanguage(code: 'mk', name: 'Macedonian'),
    TranslationLanguage(code: 'ms', name: 'Malay'),
    TranslationLanguage(code: 'mt', name: 'Maltese'),
    TranslationLanguage(code: 'mr', name: 'Marathi'),
    TranslationLanguage(code: 'no', name: 'Norwegian'),
    TranslationLanguage(code: 'fa', name: 'Persian'),
    TranslationLanguage(code: 'pl', name: 'Polish'),
    TranslationLanguage(code: 'pt', name: 'Portuguese'),
    TranslationLanguage(code: 'ro', name: 'Romanian'),
    TranslationLanguage(code: 'ru', name: 'Russian'),
    TranslationLanguage(code: 'sk', name: 'Slovak'),
    TranslationLanguage(code: 'sl', name: 'Slovenian'),
    TranslationLanguage(code: 'es', name: 'Spanish'),
    TranslationLanguage(code: 'sw', name: 'Swahili'),
    TranslationLanguage(code: 'sv', name: 'Swedish'),
    TranslationLanguage(code: 'tl', name: 'Tagalog'),
    TranslationLanguage(code: 'ta', name: 'Tamil'),
    TranslationLanguage(code: 'te', name: 'Telugu'),
    TranslationLanguage(code: 'th', name: 'Thai'),
    TranslationLanguage(code: 'tr', name: 'Turkish'),
    TranslationLanguage(code: 'uk', name: 'Ukrainian'),
    TranslationLanguage(code: 'ur', name: 'Urdu'),
    TranslationLanguage(code: 'vi', name: 'Vietnamese'),
    TranslationLanguage(code: 'cy', name: 'Welsh'),
  ];

  /// Finds a supported language by its case-insensitive language code.
  static TranslationLanguage? fromCode(String code) {
    for (final language in supported) {
      if (language.code == code.toLowerCase()) return language;
    }
    return null;
  }
}
