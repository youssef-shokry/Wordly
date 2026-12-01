import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';

enum TranslationPhase {
  initial,
  loadingPreferences,
  checkingModels,
  modelsMissing,
  downloadingModels,
  ready,
  translating,
  success,
  error,
}

class TranslationState {
  final TranslationPhase phase;
  final TranslationLanguage source;
  final TranslationLanguage target;
  final String inputText;
  final String? translatedText;
  final List<TranslationModelStatus> modelStatuses;
  final List<TranslationLanguage> missingModels;
  final bool wifiOnly;
  final String? errorMessage;

  const TranslationState({
    this.phase = TranslationPhase.initial,
    this.source = const TranslationLanguage(code: 'en', name: 'English (US)'),
    this.target = const TranslationLanguage(
      code: 'ar',
      name: 'Arabic',
      nativeName: '\u0627\u0644\u0639\u0631\u0628\u064a\u0629',
    ),
    this.inputText = '',
    this.translatedText,
    this.modelStatuses = const [],
    this.missingModels = const [],
    this.wifiOnly = true,
    this.errorMessage,
  });

  bool get isBusy =>
      phase == TranslationPhase.loadingPreferences ||
      phase == TranslationPhase.checkingModels ||
      phase == TranslationPhase.downloadingModels ||
      phase == TranslationPhase.translating;

  TranslationState copyWith({
    TranslationPhase? phase,
    TranslationLanguage? source,
    TranslationLanguage? target,
    String? inputText,
    String? translatedText,
    bool clearTranslatedText = false,
    List<TranslationModelStatus>? modelStatuses,
    List<TranslationLanguage>? missingModels,
    bool? wifiOnly,
    String? errorMessage,
    bool clearError = false,
  }) => TranslationState(
    phase: phase ?? this.phase,
    source: source ?? this.source,
    target: target ?? this.target,
    inputText: inputText ?? this.inputText,
    translatedText: clearTranslatedText
        ? null
        : translatedText ?? this.translatedText,
    modelStatuses: modelStatuses ?? this.modelStatuses,
    missingModels: missingModels ?? this.missingModels,
    wifiOnly: wifiOnly ?? this.wifiOnly,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
