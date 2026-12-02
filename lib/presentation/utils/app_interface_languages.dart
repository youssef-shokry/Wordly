import 'package:depi_final_project/models/interface_language.dart'; // Uses the interface-language model.

/// Ready-made interface-language values used by Settings.
/// (Kept here, in utils, so the model file only holds the model.)
abstract final class AppInterfaceLanguages {
  // Groups the app's interface-language values.
  static const english = InterfaceLanguage(
    code: 'EN',
    name: 'English (US)',
  ); // Defines English as shown in the interface.
  static const arabic = InterfaceLanguage(
    // Defines the app's built-in Arabic language value.
    code: 'AR', // Uses the standard short code for selection and matching.
    name: 'Arabic', // Keeps the app's existing English display label.
    nativeName:
        'العربية', // Supplies the Arabic-script label for the speaker card.
  ); // Ends the Arabic language definition.
  static const spanish = InterfaceLanguage(
    code: 'ES',
    name: 'Spanish',
  ); // Defines the Spanish option.
  static const german = InterfaceLanguage(
    code: 'DE',
    name: 'German',
  ); // Defines the German option.
  static const french = InterfaceLanguage(
    code: 'FR',
    name: 'French',
  ); // Defines the French option.

  /// Every language the user can pick from in the app.
  static const supportedLanguages = [
    english,
    arabic,
    spanish,
    german,
    french,
  ]; // Provides all options to language selectors.
} // Ends the language constants group.
