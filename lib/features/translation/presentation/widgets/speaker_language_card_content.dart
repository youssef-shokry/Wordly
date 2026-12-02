import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart'; // Supplies the language code and display names.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the established speaker-card colors.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the app's Inter text styles.
import 'package:depi_final_project/presentation/widgets/settings_widgets/language_badge.dart'; // Reuses the existing language-code badge.
import 'package:flutter/material.dart'; // Supplies the layout and text widgets used below.

/// Visual contents shared by speaker language cards.
/// Builds the shared flag, label, and language-name content for a speaker card.
class SpeakerLanguageCardContent extends StatelessWidget {
  // Renders the inside of one speaker card.
  final String speakerLabel; // Stores the caller-provided speaker text.
  final TranslationLanguage language; // Stores the language shown in this card.
  final bool highlighted; // Selects target-speaker colors when true.
  final bool compact; // Selects the small-screen arrangement when true.
  final Color?
  speakerLabelColor; // Optionally overrides the label's role-based text color.
  final bool showSpeakerLabelPill; // Chooses whether the label uses its rounded color background.

  const SpeakerLanguageCardContent({
    // Creates card contents from the parent card's values.
    super.key, // Lets AnimatedSwitcher distinguish language contents.
    required this.speakerLabel, // Requires the speaker label to display.
    required this.language, // Requires the selected language to display.
    required this.highlighted, // Requires the source or target style choice.
    required this.compact, // Requires the responsive layout choice.
    required this.speakerLabelColor, // Requires the optional text color override.
    required this.showSpeakerLabelPill, // Requires the pill or plain-text display choice.
  }); // Ends the content constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Chooses the wide or compact card arrangement.
    if (compact) return _buildCompactContents(); // Uses the compact arrangement on narrow screens.

    return Row(
      // Places the badge, text stack, and dropdown arrow side by side.
      children: [
        // Starts the wide-layout children.
        LanguageBadge(
          // Reuses the app's established circular language badge.
          code: language.code
              .toUpperCase(), // Shows the selected language's short code.
          highlighted:
              highlighted, // Uses the filled badge style for the target card.
          size: 42, // Preserves the badge size from the reference design.
          fontSize: 16, // Scales the badge code for the larger circle.
        ), // Ends the language badge.
        const SizedBox(width: 8), // Separates the badge from the text stack.
        Expanded(
          // Gives the speaker label and name the remaining card width.
          child: Column(
            // Places the speaker pill over the language name.
            mainAxisAlignment:
                MainAxisAlignment.center, // Centers both text lines vertically.
            mainAxisSize: MainAxisSize
                .min, // Uses only the height needed by the two text lines.
            children: [
              // Starts the vertically stacked text children.
              _speakerLabel(
                // Renders either a pill label or plain text as configured.
                fontSize: 16, // Preserves the wide-layout speaker-label size.
                horizontalPadding: 11, // Preserves horizontal padding when the pill is enabled.
                letterSpacing:
                    0.25, // Preserves the wide label's slight tracking.
              ), // Ends the speaker-label display.
              const SizedBox(
                height: 4,
              ), // Adds the designed gap below the speaker pill.
              FittedBox(
                // Scales long names down to stay on one line.
                fit: BoxFit.scaleDown, // Shrinks text only when the available width requires it.
                child: Text(
                  // Renders the selected language's full name.
                  language.nativeName ?? language.name, // Prefers the native-script name when available.
                  maxLines:
                      1, // Keeps the wide-layout language name on one line.
                  textDirection:
                      language.code ==
                          'ar' // Checks whether the selected language is Arabic.
                      ? TextDirection
                            .rtl // Sets Arabic typography to right-to-left.
                      : TextDirection
                            .ltr, // Keeps other language names left-to-right.
                  style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                    // Starts from the shared bold Inter style.
                    fontSize: 24, // Matches the wide-layout language-name size.
                    fontWeight: FontWeight
                        .w600, // Uses the design's semibold name weight.
                    letterSpacing:
                        -0.35, // Preserves the tight tracking on the name.
                  ), // Ends the language-name style.
                ), // Ends the language name.
              ), // Ends the scale-down wrapper.
            ], // Ends the stacked text children.
          ), // Ends the speaker and language text stack.
        ), // Ends the flexible text area.
        const SizedBox(
          width: 8,
        ), // Separates the language text from its dropdown indicator.
        const Icon(
          // Shows the menu affordance at the trailing edge.
          Icons.keyboard_arrow_down_rounded, // Uses the rounded downward-chevron icon.
          color: AppColors
              .darkGrey, // Matches the app's existing dropdown icon color.
          size: 26, // Preserves the wide-layout icon size.
        ), // Ends the dropdown icon.
      ], // Ends the wide-layout children.
    ); // Ends the wide card row.
  } // Ends the main build method.

  Widget _buildCompactContents() {
    // Builds the narrower card arrangement for phone screens.
    return Column(
      // Places a smaller speaker pill above a compact language row.
      mainAxisAlignment:
          MainAxisAlignment.center, // Centers the compact contents vertically.
      children: [
        // Starts the compact-layout children.
        _speakerLabel(
          // Renders the configured label in compact layout.
          fontSize: 12, // Preserves the compact speaker-label size.
          horizontalPadding: 9, // Preserves compact pill padding when enabled.
          letterSpacing: 0.2, // Preserves compact label tracking.
        ), // Ends the compact speaker-label display.
        const SizedBox(height: 8), // Separates the pill from the language row.
        Row(
          // Arranges the badge, name, and chevron horizontally.
          children: [
            // Starts the compact language-row children.
            LanguageBadge(
              // Reuses the language badge at a smaller size.
              code: language.code
                  .toUpperCase(), // Shows the selected language code.
              highlighted: highlighted, // Uses target styling when appropriate.
              size:
                  30, // Keeps the compact badge small enough for a phone card.
              fontSize: 11, // Scales the code to the compact badge.
            ), // Ends the compact language badge.
            const SizedBox(width: 4), // Adds a small gap after the badge.
            Expanded(
              // Assigns remaining row width to the language name.
              child: Text(
                // Displays the selected language name.
                language.nativeName ??
                    language.name, // Prefers the name in its native script.
                maxLines: 2, // Allows long names to wrap in compact cards.
                overflow: TextOverflow.ellipsis, // Truncates only when two lines are still insufficient.
                textAlign: TextAlign
                    .center, // Centers the name between its badge and chevron.
                textDirection:
                    language.code ==
                        'ar' // Checks for Arabic language text.
                    ? TextDirection
                          .rtl // Applies right-to-left text direction to Arabic.
                    : TextDirection.ltr, // Applies left-to-right text direction otherwise.
                style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                  // Starts from the shared language-name style.
                  fontSize: 14, // Uses the compact language-name size.
                  fontWeight:
                      FontWeight.w600, // Keeps the selected name semibold.
                  letterSpacing:
                      -0.15, // Preserves slight tight spacing in compact mode.
                ), // Ends the compact language-name style.
              ), // Ends the language-name text.
            ), // Ends the flexible language-name area.
            const SizedBox(width: 2), // Leaves a narrow gap before the chevron.
            const Icon(
              // Shows the compact dropdown affordance.
              Icons.keyboard_arrow_down_rounded, // Uses the rounded downward-chevron icon.
              color: AppColors
                  .darkGrey, // Matches the standard dropdown icon color.
              size: 20, // Reduces the chevron size for compact cards.
            ), // Ends the compact dropdown icon.
          ], // Ends the compact language-row children.
        ), // Ends the compact language row.
      ], // Ends the compact-layout children.
    ); // Ends the compact contents column.
  } // Ends the compact contents builder.

  Widget _speakerLabel({
    // Creates the small pill used above compact language names.
    required double fontSize, // Lets compact callers set the pill's text size.
    required double
    horizontalPadding, // Lets compact callers set the pill's side padding.
    required double
    letterSpacing, // Lets each layout preserve its existing label tracking.
  }) {
    // Starts building the speaker-label pill.
    final label = Text(
      // Builds the speaker label before choosing its presentation.
      speakerLabel, // Uses the label supplied by the parent widget.
      maxLines: 1, // Keeps the label on a single line.
      style: AppStyles.blackInterSemiBoldBlack14.copyWith(
        // Starts from the app's shared Inter style.
        fontSize: fontSize, // Applies the size selected for the current layout.
        fontWeight: FontWeight.w600, // Keeps the label semibold.
        letterSpacing: letterSpacing, // Applies layout-specific tracking.
        color:
            speakerLabelColor ?? // Uses a caller override when one is provided.
            (highlighted
                ? AppColors.darkBlue
                : AppColors.lightBlue), // Otherwise keeps role-based colors.
      ), // Ends the speaker-label text style.
    ); // Ends the speaker-label text.

    if (!showSpeakerLabelPill) {
      return label; // Returns plain text when the pill is disabled.
    }

    return Container(
      // Wraps the label in the original pill treatment by default.
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 3,
      ), // Applies the configured pill spacing.
      decoration: BoxDecoration(
        // Defines the pill background and rounded outline.
        color: highlighted
            ? AppColors.lightBlue
            : AppColors.paleBlue, // Preserves target or source fill colors.
        borderRadius: BorderRadius.circular(
          18,
        ), // Preserves the rounded pill shape.
      ), // Ends the pill decoration.
      child:
          label, // Displays the previously styled speaker text inside the pill.
    ); // Ends the speaker-label pill.
  } // Ends the speaker-label helper.
} // Ends the card-content widget.
