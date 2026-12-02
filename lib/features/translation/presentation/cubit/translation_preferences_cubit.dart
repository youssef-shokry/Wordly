import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_preferences.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../state/translation_preferences_state.dart';

/// Owns the selected language pair and the model-download network preference.
class TranslationPreferencesCubit extends Cubit<TranslationPreferencesState> {
  final GetTranslationPreferences getPreferences;
  final SaveTranslationPreferences savePreferences;
  bool _languageChangedBeforeLoad = false;
  bool _wifiChangedBeforeLoad = false;

  TranslationPreferencesCubit({
    required this.getPreferences,
    required this.savePreferences,
  }) : super(const TranslationPreferencesState());

  /// Loads saved preferences without overwriting changes made during the load.
  Future<void> initialize() async {
    try {
      final preferences = await getPreferences();
      if (!isClosed) {
        emit(
          state.copyWith(
            source: _languageChangedBeforeLoad
                ? state.source
                : preferences.source,
            target: _languageChangedBeforeLoad
                ? state.target
                : preferences.target,
            wifiOnly: _wifiChangedBeforeLoad
                ? state.wifiOnly
                : preferences.wifiOnly,
            clearError: true,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage: 'Could not load translation preferences. Default languages are selected.',
          ),
        );
      }
    }
  }

  /// Selects the source language and swaps the pair if both choices would match.
  void selectSourceLanguage(TranslationLanguage language) {
    if (language.code == state.target.code) {
      selectLanguagePair(source: state.target, target: state.source);
    } else {
      selectLanguagePair(source: language, target: state.target);
    }
  }

  /// Selects the target language and swaps the pair if both choices would match.
  void selectTargetLanguage(TranslationLanguage language) {
    if (language.code == state.source.code) {
      selectLanguagePair(source: state.target, target: state.source);
    } else {
      selectLanguagePair(source: state.source, target: language);
    }
  }

  /// Saves a valid language pair and rejects using the same language twice.
  void selectLanguagePair({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) {
    if (source.code == target.code) return;
    _languageChangedBeforeLoad = true;
    emit(state.copyWith(source: source, target: target, clearError: true));
    _persist();
  }

  /// Reverses the current source and target languages.
  void swapLanguages() =>
      selectLanguagePair(source: state.target, target: state.source);

  /// Updates whether first-time model downloads require Wi-Fi.
  void setWifiOnly(bool value) {
    _wifiChangedBeforeLoad = true;
    emit(state.copyWith(wifiOnly: value));
    _persist();
  }

  /// Captures the current state and starts saving it without blocking the UI.
  void _persist() {
    final preferences = TranslationPreferences(
      source: state.source,
      target: state.target,
      wifiOnly: state.wifiOnly,
    );
    unawaited(_save(preferences));
  }

  /// Saves preferences and exposes a friendly error if persistence fails.
  Future<void> _save(TranslationPreferences preferences) async {
    try {
      await savePreferences(preferences);
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage: 'Your translation preferences could not be saved.',
          ),
        );
      }
    }
  }
}
