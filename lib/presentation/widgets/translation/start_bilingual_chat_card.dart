import 'dart:math'
    as math; // Supplies responsive calculations for the plant illustration.

import 'package:depi_final_project/presentation/utils/app_assets.dart'; // Supplies the universal-plant illustration path.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the card background color.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the shared heading and body text styles.

import 'bilingual_chat_icon_widget.dart'; // Supplies the centered ear-and-chat icon cluster.

import 'package:flutter/material.dart'; // Supplies the stateless card and responsive layout widgets.
import 'package:flutter_svg/flutter_svg.dart'; // Renders the universal-plant SVG asset.

/// Introductory empty-state card shown before bilingual speech translation starts.
/// Shows the introductory card for the bilingual speech feature.
class StartBilingualChatCard extends StatelessWidget {
  // Keeps the card presentation stateless and reusable.
  final String sourceLanguageName; // Stores the source-language name shown in the instruction.
  final String targetLanguageName; // Stores the target-language name shown in the instruction.

  const StartBilingualChatCard({
    // Creates the introductory card for a selected language pair.
    super.key, // Lets callers preserve this card's identity in the widget tree.
    required this.sourceLanguageName, // Requires the current source-language display name.
    required this.targetLanguageName, // Requires the current target-language display name.
  }); // Ends the card constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Builds the responsive introductory card.
    return LayoutBuilder(
      // Reads the card's available width and height.
      builder: (context, constraints) {
        // Recalculates sizing when the parent constraints change.
        final width = constraints.maxWidth; // Stores the available card width for layout and text sizing.
        const plantTop = 12.0; // Leaves the requested small top inset before the universal plant.
        final plantSize = math.min(width * 0.72, 564.0).toDouble(); // Scales the plant to the card width with a reference-size cap.
        final artworkScale = (plantSize / 564)
            .clamp(0.3, 1.0)
            .toDouble(); // Scales the icons to the plant's central circle.
        final headingSize = (width * 0.048)
            .clamp(22.0, 36.0)
            .toDouble(); // Adapts the heading between phone and wide layouts.
        final bodySize = (width * 0.032)
            .clamp(14.0, 24.0)
            .toDouble(); // Adapts the instruction text to the card width.
        final headingTop = plantTop + plantSize * 0.68; // Places the heading just below the plant's center circle.
        final instructionTop =
            headingTop +
            headingSize *
                1.5; // Leaves a small gap between heading and instruction.
        final instructionText =
            'Tap the microphone below to begin live real-time translation between $sourceLanguageName and $targetLanguageName.'; // Builds the message for the selected languages.
        final instructionStyle = AppStyles.blackInterRegularBlack16.copyWith(
          // Reuses the project's regular Inter body style.
          fontSize: bodySize, // Applies the responsive instruction size.
          color: AppColors.gray, // Uses the existing dark-gray body-text color.
          height: 1.35, // Adds comfortable line spacing when the text wraps.
        ); // Ends the measured instruction style.
        final instructionPainter =
            TextPainter(
              // Measures wrapped text before choosing the card height.
              text: TextSpan(
                text: instructionText,
                style: instructionStyle,
              ), // Measures the exact text and style shown below.
              textAlign: TextAlign
                  .center, // Matches the visible instruction alignment.
              textDirection: Directionality.of(
                context,
              ), // Uses the current app text direction for measurement.
            )..layout(
              maxWidth: width * 0.84,
            ); // Uses the same width as the visible instruction.
        final contentBottom = math
            .max(
              // Finds whichever content reaches the lowest point.
              plantTop + plantSize, // Includes the bottom edge of the universal plant widget.
              instructionTop + instructionPainter.height, // Includes the bottom of the wrapped instruction text.
            )
            .toDouble(); // Stores the measured lower edge as a double.
        final cardHeight =
            contentBottom +
            50; // Adds only 12 pixels below the lowest card item.

        return Container(
          // Draws the rounded white card surface.
          width: double
              .infinity, // Fills the width allocated by the speech screen.
          height: cardHeight, // Fits the plant and text with 12 pixels of bottom padding.
          clipBehavior: Clip
              .antiAlias, // Clips artwork and text to the rounded card edges.
          decoration: BoxDecoration(
            // Defines the card fill and outer shape.
            color: AppColors.white, // Reuses the project's white card color.
            borderRadius: BorderRadius.circular(
              20,
            ), // Matches the rounded card shape in the design.
          ), // Ends the card decoration.
          child: Stack(
            // Layers the plant artwork, centered icons, and text.
            children: [
              // Starts the card's background and content layers.
              Positioned(
                // Places the universal-plant illustration behind the card content.
                left:
                    (width - plantSize) /
                    2, // Centers the square plant artwork horizontally.
                top: plantTop, // Aligns the plant artwork near the card's top center.
                width: plantSize, // Uses the responsive plant artwork width.
                height: plantSize, // Preserves the SVG's square aspect ratio.
                child: SvgPicture.asset(
                  // Renders the existing orbit and center-circle illustration.
                  AppAssets.universalPlantIcon, // Loads the universal-plant asset registered in AppAssets.
                  fit: BoxFit.contain, // Keeps the complete SVG visible without cropping.
                  semanticsLabel: 'Universal language connection', // Describes the decorative artwork to screen readers.
                ), // Ends the universal-plant SVG.
              ), // Ends the plant illustration placement.
              Positioned(
                // Centers the ear and chat badges over the plant's inner circle.
                left:
                    (width - 178 * artworkScale) /
                    2, // Centers the icon widget horizontally on the plant.
                top:
                    plantTop +
                    (plantSize - 136 * artworkScale) /
                        2, // Centers the icons within the plant's inner circle.
                width: 178 * artworkScale, // Matches the icon cluster's scaled reference width.
                height: 136 * artworkScale, // Matches the icon cluster's scaled reference height.
                child: BilingualChatIconWidget(
                  // Builds the ear and chat badges in their own stateless widget.
                  scale: artworkScale, // Fits the badges within the universal-plant center circle.
                ), // Ends the separate icon cluster widget.
              ), // Ends the centered icon widget placement.
              Positioned(
                // Places the card heading beneath the centered illustration.
                top: headingTop, // Places the heading just below the plant's center circle.
                left: 16, // Leaves horizontal room for the heading on compact screens.
                right: 16, // Keeps the heading within the rounded card edges.
                child: Text(
                  // Shows the instruction's short heading.
                  'Start Bilingual Chat', // Uses the heading displayed in the supplied design.
                  textAlign:
                      TextAlign.center, // Centers the heading across the card.
                  style: AppStyles.blackInterBoldBlack22.copyWith(
                    // Reuses the project's Inter heading style.
                    fontSize:
                        headingSize, // Applies the responsive heading size.
                    fontWeight: FontWeight
                        .w600, // Matches the medium-semibold reference weight.
                    letterSpacing:
                        -0.45, // Keeps the heading's letter spacing compact.
                  ), // Ends the heading style.
                ), // Ends the heading text.
              ), // Ends the heading placement.
              Positioned(
                // Places the explanatory instruction below the heading.
                top:
                    instructionTop, // Places the instruction below the heading.
                left: width * 0.08, // Keeps the paragraph inset from the card's left edge.
                right: width * 0.08, // Keeps the paragraph inset from the card's right edge.
                child: Text(
                  // Shows how the user will begin live translation.
                  instructionText, // Reflects the currently selected language pair.
                  textAlign: TextAlign
                      .center, // Centers the wrapped instruction lines.
                  style: instructionStyle, // Reuses the style used to measure card height.
                ), // Ends the instruction text.
              ), // Ends the instruction placement.
            ], // Ends the card's layered children.
          ), // Ends the illustration and content stack.
        ); // Ends the card surface.
      }, // Ends the responsive layout builder.
    ); // Ends the card's responsive layout.
  } // Ends the stateless card build method.
} // Ends the stateless introductory card widget.
