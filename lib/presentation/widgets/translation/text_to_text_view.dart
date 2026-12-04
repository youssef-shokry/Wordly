import 'package:depi_final_project/presentation/widgets/translation/ready_to_translate_state.dart';
import 'package:depi_final_project/presentation/widgets/translation/speaker_language_pair_selector.dart';
import 'package:depi_final_project/presentation/widgets/translation/text_translation_input_card.dart';
import 'package:depi_final_project/presentation/widgets/translation/translation_result_card.dart';
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../../features/translation/domain/entities/translation_language.dart';
import '../../../features/translation/presentation/state/translation_models_state.dart';
import '../../../features/translation/presentation/state/translation_preferences_state.dart';
import '../../../features/translation/presentation/state/translation_state.dart';
import 'missing_translation_models_panel.dart';

/// Renders the translation screen from state and callbacks supplied by its page.
class TextToTextView extends StatelessWidget {
  static const maxCharacters = 5000;
  static const languages = TranslationLanguage.supported;

  final TranslationPreferencesState preferences;
  final TranslationModelsState models;
  final TranslationState translation;
  final TextEditingController controller;
  final bool isSpeaking;
  final VoidCallback onPaste;
  final VoidCallback onListenSource;
  final VoidCallback onClear;
  final VoidCallback onTranslate;
  final ValueChanged<String> onChanged;
  final ValueChanged<TranslationLanguage> onSourceChanged;
  final ValueChanged<TranslationLanguage> onTargetChanged;
  final VoidCallback onSwap;
  final VoidCallback onDownload;
  final ValueChanged<String> onListenTranslation;
  final bool isFavorite;
  final ValueChanged<bool> onFavoriteChanged;

  const TextToTextView({
    super.key,
    required this.preferences,
    required this.models,
    required this.translation,
    required this.controller,
    required this.isSpeaking,
    required this.onPaste,
    required this.onListenSource,
    required this.onClear,
    required this.onTranslate,
    required this.onChanged,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
    required this.onDownload,
    required this.onListenTranslation,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final target = preferences.target;
    final isBusy =
        translation.phase == TranslationPhase.translating ||
        models.phase == TranslationModelsPhase.checking ||
        models.phase == TranslationModelsPhase.downloading;

    return ColoredBox(
      color: AppColors.lightBg,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(top: 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpeakerLanguagePairSelector(
                    source: preferences.source,
                    target: target,
                    languages: languages,
                    onSourceChanged: onSourceChanged,
                    onTargetChanged: onTargetChanged,
                    onSwap: onSwap,
                    sourceSpeakerLabel: 'FROM',
                    targetSpeakerLabel: 'TO',
                    speakerLabelColor: AppColors.darkGrey,
                    showSpeakerLabelPill: false,
                  ),
                  const SizedBox(height: 14),
                  TextTranslationInputCard(
                    controller: controller,
                    sourceName: preferences.source.name,
                    maxCharacters: maxCharacters,
                    onPaste: onPaste,
                    onListenSource: onListenSource,
                    isSpeaking: isSpeaking,
                    onClear: onClear,
                    onTranslate: onTranslate,
                    onChanged: onChanged,
                    isBusy: isBusy,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (models.missing.isNotEmpty)
            SliverToBoxAdapter(
              child: MissingTranslationModelsPanel(
                languages: models.missing,
                isDownloading:
                    models.phase == TranslationModelsPhase.downloading,
                onDownload: onDownload,
              ),
            ),
          if (isBusy)
            const SliverToBoxAdapter(
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.electricBlue,
                backgroundColor: AppColors.paleBlue,
              ),
            ),
          if (translation.translatedText case final translatedText?)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 20, top: 8),
              sliver: SliverToBoxAdapter(
                child: TranslationResultCard(
                  targetLanguage: target.name,
                  targetNativeName: target.nativeName,
                  translatedText: translatedText,
                  isRtl: target.isRtl,
                  isFavorite: isFavorite,
                  onFavoriteChanged: onFavoriteChanged,
                  isSpeaking: isSpeaking,
                  onListen: () => onListenTranslation(translatedText),
                ),
              ),
            )
          else
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 20),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: ReadyToTranslateState(),
              ),
            ),
        ],
      ),
    );
  }
}
