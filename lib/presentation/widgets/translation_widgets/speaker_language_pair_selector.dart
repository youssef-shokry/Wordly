import 'package:depi_final_project/models/language.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/translation_widgets/language_swap_button.dart';
import 'package:depi_final_project/presentation/widgets/translation_widgets/speaker_language_card.dart';
import 'package:flutter/material.dart';

/// Selects and swaps the languages assigned to two speakers.
class SpeakerLanguagePairSelector extends StatelessWidget {
  final Language source;
  final Language target;
  final List<Language> languages;
  final ValueChanged<Language> onSourceChanged;
  final ValueChanged<Language> onTargetChanged;
  final VoidCallback onSwap;
  final String sourceSpeakerLabel;
  final String targetSpeakerLabel;
  final Color sourceCardBackgroundColor;
  final Color targetCardBackgroundColor;

  const SpeakerLanguagePairSelector({
    super.key,
    required this.source,
    required this.target,
    required this.languages,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
    this.sourceSpeakerLabel = 'Speaker A',
    this.targetSpeakerLabel = 'Speaker B',
    this.sourceCardBackgroundColor = AppColors.wight,
    this.targetCardBackgroundColor = AppColors.wight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final gap = compact ? 6.0 : 8.0;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 654),
            child: Row(
              children: [
                Expanded(
                  child: SpeakerLanguageCard(
                    speakerLabel: sourceSpeakerLabel,
                    language: source,
                    languages: languages,
                    compact: compact,
                    slideFrom: const Offset(1, 0),
                    backgroundColor: sourceCardBackgroundColor,
                    onChanged: onSourceChanged,
                  ),
                ),
                SizedBox(width: gap),
                LanguageSwapButton(
                  onPressed: onSwap,
                  size: compact ? 40 : 55,
                ),
                SizedBox(width: gap),
                Expanded(
                  child: SpeakerLanguageCard(
                    speakerLabel: targetSpeakerLabel,
                    language: target,
                    languages: languages,
                    compact: compact,
                    slideFrom: const Offset(-1, 0),
                    highlighted: true,
                    backgroundColor: targetCardBackgroundColor,
                    onChanged: onTargetChanged,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
