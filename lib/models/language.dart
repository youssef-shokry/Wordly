/// Simple data model that describes one language the app supports.
class Language {
  /// Short language code shown in the UI (e.g. 'EN', 'AR').
  final String code;
  /// Full display name of the language (e.g. 'English (US)').
  final String name;
  /// Optional name in the language's own script (e.g. 'العربية').
  final String? nativeName;

  const Language({required this.code, required this.name, this.nativeName});
}
