import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';

/// Describes the current model check or download operation.
enum TranslationModelsPhase {
  initial,
  checking,
  missing,
  downloading,
  ready,
  error,
}

/// Holds model statuses, missing languages, and errors for the selected pair.
class TranslationModelsState {
  final TranslationModelsPhase phase;
  final List<TranslationLanguage> languages;
  final List<TranslationModelStatus> statuses;
  final List<TranslationLanguage> missing;
  final String? errorMessage;

  const TranslationModelsState({
    this.phase = TranslationModelsPhase.initial,
    this.languages = const [],
    this.statuses = const [],
    this.missing = const [],
    this.errorMessage,
  });

  /// Creates an updated state and can explicitly clear its error.
  TranslationModelsState copyWith({
    TranslationModelsPhase? phase,
    List<TranslationLanguage>? languages,
    List<TranslationModelStatus>? statuses,
    List<TranslationLanguage>? missing,
    String? errorMessage,
    bool clearError = false,
  }) => TranslationModelsState(
    phase: phase ?? this.phase,
    languages: languages ?? this.languages,
    statuses: statuses ?? this.statuses,
    missing: missing ?? this.missing,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
