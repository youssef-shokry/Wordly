import '../entities/translation_language.dart';

/// Defines the domain operation for translating text between two languages.
abstract interface class TranslationRepository {
  Future<String> translate({
    required TranslationLanguage source,
    required TranslationLanguage target,
    required String text,
  });
}
