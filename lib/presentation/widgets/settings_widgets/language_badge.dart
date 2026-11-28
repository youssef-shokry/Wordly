import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies badge fill, outline, and text colors.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the standard badge text styles.
import 'package:flutter/material.dart'; // Supplies the circular container and text widgets.

/// Small circle showing a language code. [highlighted] = filled blue
/// (the target language), otherwise a pale circle with a blue outline.
class LanguageBadge extends StatelessWidget { // Renders a circular badge containing a language code.
  final String code; // Stores the short language code displayed inside the badge.
  final bool highlighted; // Selects filled target styling instead of outlined source styling.
  final double size; // Lets larger speaker cards reuse this badge at a larger diameter.
  final double fontSize; // Lets each badge size choose a matching code-text size.

  const LanguageBadge({ // Creates a badge with optional visual sizing and role styling.
    super.key, // Lets callers preserve widget identity in the tree.
    required this.code, // Requires the language code to display.
    this.highlighted = false, // Uses source styling unless the caller marks it as highlighted.
    this.size = 30, // Preserves the original badge diameter for existing settings uses.
    this.fontSize = 10, // Preserves the original code font size for existing settings uses.
  }); // Ends the badge constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) { // Builds the circular language badge.
    return Container( // Creates the badge's fixed-size circular surface.
      width: size, // Applies the configurable diameter as the badge width.
      height: size, // Applies the same diameter as the badge height.
      alignment: Alignment.center, // Centers the language code in the circle.
      decoration: BoxDecoration( // Defines the fill and optional source outline.
        shape: BoxShape.circle, // Makes the badge circular.
        color: highlighted ? AppColors.electricBlue : AppColors.paleBlue, // Fills target badges blue and source badges pale blue.
        border: highlighted // Omits the outline for filled target badges.
            ? null // Leaves filled target badges without an outline.
            : Border.all(color: AppColors.lightBlue, width: 1), // Outlines source badges in light blue.
      ), // Ends the badge decoration.
      child: Text( // Displays the badge's short language code.
        code, // Uses the code supplied by the parent.
        style: highlighted // Selects white text for a filled target badge.
            ? AppStyles.blackInterSemiBoldWhite10.copyWith(fontSize: fontSize) // Sizes white code text inside a filled target badge.
            : AppStyles.blackInterSemiBoldElectricBlue10.copyWith( // Uses blue text on outlined source badges.
                fontSize: fontSize, // Sizes blue code text inside the outlined source badge.
              ), // Ends the outlined badge text style.
      ), // Ends the code text.
    ); // Ends the circular badge container.
  } // Ends the badge build method.
} // Ends the language badge widget.
