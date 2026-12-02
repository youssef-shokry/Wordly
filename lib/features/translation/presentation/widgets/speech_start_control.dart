import 'package:depi_final_project/presentation/utils/app_assets.dart'; // Supplies the registered white microphone asset.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the button, ring, and hint colors.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the shared instruction text style.
import 'package:flutter/material.dart'; // Supplies stateless layout, touch, and circular surface widgets.
import 'package:flutter_svg/flutter_svg.dart'; // Renders the microphone SVG inside the button.

/// Microphone button and hint shown below the bilingual-chat card.
/// Starts speech input when available and displays its current hint.
class SpeechStartControl extends StatelessWidget {
  // Keeps the microphone button and hint reusable across screens.
  final VoidCallback onPressed; // Requires a handler for every microphone tap.

  const SpeechStartControl({
    // Creates the speech-start control with an optional action.
    super.key, // Lets callers preserve this widget's identity in the tree.
    required this.onPressed, // Connects microphone taps to their screen action.
  }); // Ends the speech-start control constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Builds the microphone control and its hint.
    return Column(
      // Stacks the circular button above its instruction row.
      mainAxisSize:
          MainAxisSize.min, // Uses only the height needed by the component.
      children: [
        // Starts the button and helper-text children.
        Material(
          // Provides the blue circular microphone button surface and its shadow.
          color: AppColors
              .electricBlue, // Uses the app's bright blue action color.
          elevation: 4, // Lifts the button slightly above the white card.
          shadowColor: AppColors.darkBlue.withAlpha(
            70,
          ), // Tints the soft button shadow with the app's dark blue.
          shape: const CircleBorder(), // Keeps the microphone button circular.
          child: InkWell(
            // Makes the microphone button respond to taps.
            customBorder: const CircleBorder(), // Clips the tap effect to the circular button.
            onTap: onPressed, // Leaves the tap ready for the future speech logic integration.
            child: SizedBox.square(
              // Sets the microphone button diameter.
              dimension: 92, // Matches the blue button size in the reference.
              child: Center(
                // Centers the white microphone artwork.
                child: SvgPicture.asset(
                  // Renders the microphone from the existing assets folder.
                  AppAssets
                      .micIcon, // Uses the app-wide microphone asset constant.
                  width: 20, // Scales the microphone to the size shown in the design.
                  height: 30, // Preserves the microphone's tall proportions.
                  semanticsLabel: 'Start speaking', // Describes the button icon to screen readers.
                ), // Ends the microphone SVG.
              ), // Ends the centered microphone image.
            ), // Ends the microphone button area.
          ), // Ends the tappable button.
        ), // Ends the circular microphone button.
        const SizedBox(height: 8), // Separates the button from its helper text.
        Row(
          // Places the touch hint beside its instruction text.
          mainAxisAlignment: MainAxisAlignment
              .center, // Centers the complete hint below the button.
          children: [
            // Starts the touch icon and instruction children.
            Icon(
              // Shows a touch gesture glyph before the instruction.
              Icons.touch_app_outlined, // Reuses a Material touch icon because no hand asset exists.
              color:
                  AppColors.gray, // Matches the instruction's muted gray color.
              size: 20, // Keeps the gesture icon visually secondary.
            ), // Ends the touch gesture icon.
            const SizedBox(width: 8), // Separates the icon from the hint text.
            Flexible(
              // Lets the instruction wrap on narrower screens.
              child: Text(
                // Displays the microphone and live-speech hint.
                'Tap the mic to start speaking', // Describes the action without promising live translation.
                maxLines: 2, // Allows a second line on small devices without overflow.
                textAlign: TextAlign.start, // Keeps wrapped lines aligned after the gesture icon.
                style: AppStyles.blackInterRegularBlack16.copyWith(
                  // Reuses the app's regular Inter text style.
                  fontSize: MediaQuery.sizeOf(context).width < 360
                      ? 13
                      : 16, // Slightly reduces the hint on narrow phones.
                  color: AppColors.gray, // Uses the existing gray used by other instructions.
                ), // Ends the helper-text style.
              ), // Ends the helper text.
            ), // Ends the flexible text area.
          ], // Ends the touch hint children.
        ), // Ends the centered hint row.
      ], // Ends the component children.
    ); // Ends the speech-start control layout.
  } // Ends the stateless widget build method.
} // Ends the stateless speech-start control.
