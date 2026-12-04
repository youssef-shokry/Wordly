import 'package:depi_final_project/presentation/utils/app_assets.dart'; // Supplies the registered white swap SVG path.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the button's blue fill color.
import 'package:flutter/material.dart'; // Supplies Material, interaction, and animation widgets.
import 'package:flutter_svg/flutter_svg.dart'; // Renders the SVG swap artwork.

/// Circular control that swaps the selected language pair.
/// Animates a button that swaps the source and target languages.
class LanguageSwapButton extends StatefulWidget {
  // Defines the configurable swap-button widget.
  final VoidCallback
  onPressed; // Stores the action called when the button is tapped.
  final double size; // Stores the outer diameter selected by the parent layout.
  final Color
  backgroundColor; // Stores the button fill color supplied by its parent.
  final Color iconColor; // Stores the SVG arrow tint supplied by its parent.

  const LanguageSwapButton({
    // Creates the button with its action and dimensions.
    super.key, // Lets callers provide a stable widget-tree key.
    required this.onPressed, // Requires the language-swap action.
    required this.size, // Requires the button diameter from the parent.
    this.backgroundColor = AppColors
        .darkBlue, // Preserves the original blue button fill by default.
    this.iconColor =
        AppColors.white, // Preserves the original white arrows by default.
  }); // Ends the public button constructor.

  @override // Implements the required StatefulWidget state factory.
  State<LanguageSwapButton> createState() => _LanguageSwapButtonState(); // Creates state for the rotation animation.
} // Ends the swap-button widget declaration.

/// Controls the swap button's rotation animation and tap interaction.
class _LanguageSwapButtonState extends State<LanguageSwapButton> {
  // Owns the swap icon's animation progress.
  double _turns = 0; // Tracks cumulative half-turns for repeated taps.

  @override // Implements the required StatefulWidget build method.
  Widget build(BuildContext context) {
    // Builds the circular button and its rotating SVG.
    return Material(
      // Supplies the Material surface for the tap interaction.
      color: widget
          .backgroundColor, // Fills the button with the caller-selected color.
      shape: const CircleBorder(), // Keeps the button circular.
      child: InkWell(
        // Makes the circular surface respond to taps.
        customBorder: const CircleBorder(), // Clips the interaction highlight to the circle.
        onTap: () {
          // Handles taps by animating the icon and notifying the parent.
          setState(
            () => _turns += 0.5,
          ); // Advances the icon by half a turn for a visible spin.
          widget.onPressed(); // Runs the parent's language-swap callback.
        }, // Ends the tap handler.
        child: SizedBox.square(
          // Constrains the control to equal width and height.
          dimension: widget
              .size, // Uses the diameter supplied by the responsive selector.
          child: AnimatedRotation(
            // Animates the swap artwork after each tap.
            turns: _turns, // Uses the accumulated number of turns as the animation target.
            duration: const Duration(
              milliseconds: 360,
            ), // Preserves the existing animation timing.
            curve: Curves
                .easeInOutCubic, // Smooths the icon's rotation at both ends.
            child: Padding(
              // Keeps the SVG inset within the circular button.
              padding: const EdgeInsets.all(
                10.0,
              ), // Preserves the existing icon padding.
              child: SvgPicture.asset(
                // Loads and draws the registered SVG asset.
                AppAssets.whiteSwitchIcon, // Reuses the app-wide white switch icon constant.
                width: widget.size >= 60
                    ? 30
                    : 24, // Scales the icon for wide and compact buttons.
                colorFilter: ColorFilter.mode(
                  widget.iconColor,
                  BlendMode.srcIn,
                ), // Tints the SVG to stay visible on custom fills.
                semanticsLabel: 'Swap languages', // Gives screen readers a useful icon description.
              ), // Ends the SVG image.
            ), // Ends the icon padding.
          ), // Ends the rotation animation.
        ), // Ends the square button hit area.
      ), // Ends the tap interaction.
    ); // Ends the circular Material button.
  } // Ends the swap-button build method.
} // Ends the swap-button state class.
