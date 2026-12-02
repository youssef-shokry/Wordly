import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart'; // Supplies the source and target language data type.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the default card color.

import 'language_swap_button.dart'; // Provides the animated swap control.
import 'speaker_language_card.dart'; // Provides each selectable speaker card.

import 'package:flutter/material.dart'; // Provides the Flutter layout, color, and widget APIs.

/// Selects and swaps the languages assigned to two speakers.
/// Combines two speaker language cards with language selection and swap actions.
class SpeakerLanguagePairSelector extends StatelessWidget {
  // Composes both cards and the control between them.
  final TranslationLanguage
  source; // Stores the currently selected source language.
  final TranslationLanguage
  target; // Stores the currently selected target language.
  final List<TranslationLanguage>
  languages; // Supplies the options shown by both card menus.
  final ValueChanged<TranslationLanguage>
  onSourceChanged; // Reports a new source-language choice to the parent.
  final ValueChanged<TranslationLanguage>
  onTargetChanged; // Reports a new target-language choice to the parent.
  final VoidCallback
  onSwap; // Asks the parent to exchange the selected languages.
  final String
  sourceSpeakerLabel; // Sets the text displayed for the first speaker.
  final String
  targetSpeakerLabel; // Sets the text displayed for the second speaker.
  final Color sourceCardBackgroundColor; // Sets the first card's fill color.
  final Color targetCardBackgroundColor; // Sets the second card's fill color.
  final Color
  swapButtonBackgroundColor; // Sets the center swap control's fill color.
  final Color
  swapButtonIconColor; // Sets the SVG arrow color inside the swap control.
  final Color?
  speakerLabelColor; // Optionally overrides both speaker-label text colors.
  final bool
  showSpeakerLabelPill; // Chooses between pill and plain-text speaker labels.

  const SpeakerLanguagePairSelector({
    // Creates a selector while allowing the parent to configure its content.
    super.key, // Lets callers identify this widget in the Flutter tree.
    required this.source, // Requires the selected source language.
    required this.target, // Requires the selected target language.
    required this.languages, // Requires the list of selectable languages.
    required this.onSourceChanged, // Requires a callback for source changes.
    required this.onTargetChanged, // Requires a callback for target changes.
    required this.onSwap, // Requires a callback for the swap action.
    this.sourceSpeakerLabel =
        'Speaker A', // Keeps the default first-speaker label from the design.
    this.targetSpeakerLabel =
        'Speaker B', // Keeps the default second-speaker label from the design.
    this.sourceCardBackgroundColor =
        AppColors.white, // Preserves the original white first card by default.
    this.targetCardBackgroundColor =
        AppColors.white, // Preserves the original white second card by default.
    this.swapButtonBackgroundColor = AppColors
        .darkBlue, // Preserves the original blue swap button by default.
    this.swapButtonIconColor =
        AppColors.white, // Preserves the original white swap arrows by default.
    this.speakerLabelColor, // Uses role-based label colors unless a caller overrides them.
    this.showSpeakerLabelPill =
        true, // Preserves the rounded speaker-label pills by default.
  }); // Ends the selector constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Builds the responsive selector row.
    return LayoutBuilder(
      // Reads the width available from the parent screen.
      builder: (context, constraints) {
        // Rebuilds the row when its available width changes.
        final compact =
            constraints.maxWidth <
            560; // Uses compact card contents on narrow screens.
        final gap = compact
            ? 6.0
            : 8.0; // Matches the existing spacing for each layout size.

        return Center(
          // Centers the selector when the screen is wider than its maximum width.
          child: ConstrainedBox(
            // Prevents the row from growing beyond the design's intended width.
            constraints: const BoxConstraints(
              maxWidth: 654,
            ), // Caps the pair width at 654 logical pixels.
            child: Row(
              // Keeps both speaker cards and the swap control in one row.
              children: [
                // Starts the ordered row children.
                Expanded(
                  // Gives the source card its share of the remaining width.
                  child: SpeakerLanguageCard(
                    // Builds the selectable source-language card.
                    speakerLabel: sourceSpeakerLabel, // Passes the caller-provided source label.
                    language: source, // Displays the current source language.
                    languages:
                        languages, // Shares the available language options.
                    compact: compact, // Uses compact inner content when needed.
                    slideFrom: const Offset(1, 0), // Slides a newly selected source value in from the right.
                    backgroundColor: sourceCardBackgroundColor, // Applies the caller's source-card color.
                    speakerLabelColor: speakerLabelColor, // Passes the optional source-label color override.
                    showSpeakerLabelPill: showSpeakerLabelPill, // Passes the label pill or plain-text choice.
                    onChanged: onSourceChanged, // Sends source-language menu choices to the parent.
                  ), // Ends the source card.
                ), // Ends the source card width allocation.
                SizedBox(
                  width: gap,
                ), // Leaves the designed gap before the swap button.
                LanguageSwapButton(
                  // Builds the animated language-swap control.
                  onPressed: onSwap, // Connects the control to the parent's swap behavior.
                  size: compact ? 40 : 55, // Preserves the current compact and wide button sizes.
                  backgroundColor: swapButtonBackgroundColor, // Applies the caller's swap-button fill color.
                  iconColor: swapButtonIconColor, // Applies the caller's swap-arrow color.
                ), // Ends the swap control.
                SizedBox(
                  width: gap,
                ), // Leaves the designed gap after the swap button.
                Expanded(
                  // Gives the target card its share of the remaining width.
                  child: SpeakerLanguageCard(
                    // Builds the selectable target-language card.
                    speakerLabel: targetSpeakerLabel, // Passes the caller-provided target label.
                    language: target, // Displays the current target language.
                    languages:
                        languages, // Shares the available language options.
                    compact: compact, // Uses compact inner content when needed.
                    slideFrom: const Offset(
                      -1,
                      0,
                    ), // Slides a newly selected target value in from the left.
                    highlighted: true, // Retains the highlighted appearance of the target card.
                    backgroundColor: targetCardBackgroundColor, // Applies the caller's target-card color.
                    speakerLabelColor: speakerLabelColor, // Passes the optional target-label color override.
                    showSpeakerLabelPill: showSpeakerLabelPill, // Passes the label pill or plain-text choice.
                    onChanged: onTargetChanged, // Sends target-language menu choices to the parent.
                  ), // Ends the target card.
                ), // Ends the target card width allocation.
              ], // Ends the ordered row children.
            ), // Ends the language-pair row.
          ), // Ends the maximum-width constraint.
        ); // Ends the centered selector.
      }, // Ends the responsive layout builder.
    ); // Ends the width-aware layout.
  } // Ends the selector build method.
} // Ends the selector widget.
