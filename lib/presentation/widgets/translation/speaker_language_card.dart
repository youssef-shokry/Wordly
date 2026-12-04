import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart'; // Supplies language values for the card and menu.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the default card and menu colors.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the app's menu text style.
import 'package:depi_final_project/presentation/widgets/translation/speaker_language_card_content.dart';


import 'package:flutter/material.dart'; // Supplies popup menus, layout, and animation widgets.

/// Rounded, selectable language card for one speaker.
/// Shows one selected language and opens its language picker when tapped.
class SpeakerLanguageCard extends StatelessWidget {
  // Defines one independently reusable language card.
  final String speakerLabel; // Stores the label shown above the language name.
  final TranslationLanguage
  language; // Stores the currently selected language for this card.
  final List<TranslationLanguage>
  languages; // Supplies all language choices to the popup menu.
  final ValueChanged<TranslationLanguage>
  onChanged; // Reports the newly selected language to the parent.
  final bool
  highlighted; // Selects target-card badge and label colors when true.
  final bool compact; // Selects compact card contents on narrow screens.
  final Offset
  slideFrom; // Sets the side from which replacement content animates in.
  final Color
  backgroundColor; // Allows each screen to choose this card's fill color.
  final Color? speakerLabelColor; // Optionally overrides the label text color.
  final bool showSpeakerLabelPill; // Chooses whether the label is wrapped in a colored pill.

  const SpeakerLanguageCard({
    // Creates a card from the values provided by its parent.
    super.key, // Lets callers preserve identity in the widget tree.
    required this.speakerLabel, // Requires the text identifying this speaker.
    required this.language, // Requires this card's selected language.
    required this.languages, // Requires the menu's supported language list.
    required this.onChanged, // Requires a handler for menu selections.
    required this.compact, // Requires the parent to specify the responsive layout mode.
    required this.slideFrom, // Requires the parent to specify animation direction.
    this.highlighted =
        false, // Uses source-card styling unless explicitly highlighted.
    this.backgroundColor =
        AppColors.white, // Keeps the original white card fill by default.
    this.speakerLabelColor, // Uses source or target label colors unless overridden.
    this.showSpeakerLabelPill =
        true, // Keeps the original pill style unless disabled.
  }); // Ends the card constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Builds the selectable card and its menu.
    final selectedLanguage = languages.firstWhere(
      // Resolves the value to an object present in the menu.
      (item) =>
          item.code ==
          language
              .code, // Matches language objects by their stable language code.
      orElse: () => language, // Keeps the supplied value if it is absent from the options list.
    ); // Finishes resolving the selected menu value.

    return SizedBox(
      // Gives the card a fixed height while filling its allocated row width.
      height: 92, // Lowers the card slightly while keeping its contents vertically centered.
      width: double.infinity, // Lets Expanded determine the card width.
      child: PopupMenuButton<TranslationLanguage>(
        // Makes the whole card open a language-selection menu.
        tooltip: 'Select $speakerLabel language', // Announces the card's action to assistive technology.
        position:
            PopupMenuPosition.under, // Places the menu below the selected card.
        borderRadius: BorderRadius.circular(
          20,
        ), // Rounds the popup's interaction shape.
        color: AppColors.white, // Keeps the language menu white regardless of the card fill.
        onSelected:
            onChanged, // Passes the chosen language to the parent callback.
        itemBuilder: (context) =>
            languages // Builds one menu option for every supported language.
                .map(
                  // Converts each language model into a popup menu item.
                  (item) => PopupMenuItem<TranslationLanguage>(
                    // Associates the item with its language value.
                    value: item, // Returns this language when the option is selected.
                    child: Text(
                      // Shows the language's display name in the menu.
                      item.nativeName ?? item.name, // Prefers a native-script name when one is available.
                      textDirection:
                          item.code ==
                              'ar' // Checks whether this option is Arabic.
                          ? TextDirection
                                .rtl // Displays Arabic text right to left.
                          : TextDirection.ltr, // Displays other language names left to right.
                      style: AppStyles.blackInterSemiBoldBlack14, // Reuses the existing menu text style.
                    ), // Ends the menu label.
                  ), // Ends one language menu item.
                ) // Ends mapping over supported languages.
                .toList(), // Supplies the popup menu with a concrete item list.
        child: DecoratedBox(
          // Paints the selectable card behind its contents.
          decoration: BoxDecoration(
            // Defines the card fill and rounded corners.
            color: backgroundColor, // Uses the background color supplied by the caller.
            borderRadius: BorderRadius.circular(
              20,
            ), // Preserves the current card corner radius.
          ), // Ends the card decoration.
          child: Padding(
            // Keeps card contents inset from the rounded edges.
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 16,
            ), // Preserves responsive horizontal spacing.
            child: AnimatedSwitcher(
              // Animates language content when the selected code changes.
              duration: const Duration(
                milliseconds: 360,
              ), // Preserves the current transition duration.
              switchInCurve:
                  Curves.easeOutCubic, // Eases new content into the card.
              switchOutCurve:
                  Curves.easeInCubic, // Eases old content out of the card.
              transitionBuilder: (child, animation) {
                // Defines how old and new content move.
                final curvedAnimation = CurvedAnimation(
                  // Applies the shared in-out easing curve.
                  parent: animation, // Uses AnimatedSwitcher's progress for this transition.
                  curve: Curves
                      .easeInOutCubic, // Smooths the slide in both directions.
                ); // Ends the curved animation wrapper.

                return FadeTransition(
                  // Fades content as it moves between language values.
                  opacity: curvedAnimation, // Uses the eased progress for the opacity animation.
                  child: SlideTransition(
                    // Slides replacement content across the card.
                    position:
                        Tween<Offset>(
                          // Interpolates from the configured side to the resting position.
                          begin: slideFrom, // Starts at the side opposite the other speaker card.
                          end: Offset.zero, // Finishes centered in this card.
                        ).animate(
                          curvedAnimation,
                        ), // Drives the slide with the eased animation.
                    child: child, // Displays the incoming or outgoing card contents.
                  ), // Ends the slide transition.
                ); // Ends the fade transition.
              }, // Ends the transition builder.
              child: SpeakerLanguageCardContent(
                // Builds the badge, label, language name, and arrow.
                key: ValueKey(
                  selectedLanguage.code,
                ), // Triggers the switch animation when language changes.
                speakerLabel: speakerLabel, // Passes this card's configurable speaker text.
                language: selectedLanguage, // Passes the resolved language for display.
                highlighted:
                    highlighted, // Applies source or target visual treatment.
                compact:
                    compact, // Passes through the responsive layout choice.
                speakerLabelColor: speakerLabelColor, // Passes the optional label color into the content widget.
                showSpeakerLabelPill: showSpeakerLabelPill, // Passes the label presentation choice into the content widget.
              ), // Ends the card contents.
            ), // Ends the animated contents area.
          ), // Ends card content padding.
        ), // Ends the decorated card.
      ), // Ends the selectable popup card.
    ); // Ends the fixed-size card.
  } // Ends the card build method.
} // Ends the speaker language card widget.
