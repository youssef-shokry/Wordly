/// Simple data model that describes one language the app supports.
class InterfaceLanguage {
  // Represents an available interface-language choice.
  /// Short language code shown in the UI (e.g. 'EN', 'AR').
  final String
  code; // Stores the short code used to identify and compare languages.
  /// Full display name of the language (e.g. 'English (US)').
  final String
  name; // Stores the language name shown in the app's standard interface.
  /// Optional name in the language's own script (e.g. 'العربية').
  final String?
  nativeName; // Stores an optional label written in the language's own script.

  const InterfaceLanguage({
    // Keeps language values immutable and compile-time friendly.
    required this.code, // Requires the short identifier used for matching languages.
    required this.name, // Requires the app's standard display name.
    this.nativeName, // Allows a native-script name without requiring it for every language.
  }); // Ends the language constructor.
} // Ends the language model.
