import 'package:depi_final_project/presentation/utils/app_assets.dart'; // Supplies the ear and chat SVG paths.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies the icon badge background colors.
import 'package:flutter/material.dart'; // Supplies the stateless layout and decoration widgets.
import 'package:flutter_svg/flutter_svg.dart'; // Renders the existing ear and chat artwork.

/// Overlapping ear and chat badges centered over the universal-plant artwork.
class BilingualChatIconWidget extends StatelessWidget {
  // Keeps the icon cluster independently reusable and stateless.
  final double scale; // Scales the cluster to fit the universal-plant center.

  const BilingualChatIconWidget({
    // Creates the icon cluster at the requested scale.
    super.key, // Lets callers preserve this widget's identity in the tree.
    required this.scale, // Requires the parent to provide the responsive artwork scale.
  }); // Ends the icon-widget constructor.

  @override // Implements the required StatelessWidget build method.
  Widget build(BuildContext context) {
    // Builds the overlapping language illustration badges.
    return SizedBox(
      // Gives the icon cluster its reference proportions.
      width:
          178 *
          scale, // Sizes the combined badge group to fit the plant's center.
      height:
          136 * scale, // Preserves the cluster's original vertical proportions.
      child: Stack(
        // Places the chat badge over the ear badge.
        clipBehavior:
            Clip.none, // Allows the chat badge to overlap the ear circle.
        children: [
          // Starts the two icon badge layers.
          Positioned(
            // Places the larger ear badge at the cluster's upper-left.
            left: 0, // Aligns the ear badge to the cluster's left edge.
            top: 0, // Aligns the ear badge to the cluster's top edge.
            width: 136 * scale, // Scales the ear badge's circular diameter.
            height: 136 * scale, // Keeps the ear badge circular.
            child: DecoratedBox(
              // Draws the tinted circle behind the ear artwork.
              decoration: BoxDecoration(
                // Defines the ear badge's color and circular shape.
                color: AppColors.paleBlue.withAlpha(
                  215,
                ), // Softens the existing pale blue over the white card.
                shape: BoxShape.circle, // Makes the ear badge a circle.
              ), // Ends the ear badge decoration.
              child: Center(
                // Centers the ear SVG inside its background.
                child: SvgPicture.asset(
                  // Renders the existing ear illustration.
                  AppAssets
                      .earIcon, // Loads the ear asset registered in AppAssets.
                  width: 52 * scale, // Scales the ear artwork with the badge.
                  semanticsLabel: 'Listening ear', // Describes the ear artwork to screen readers.
                ), // Ends the ear SVG.
              ), // Ends the centered ear image.
            ), // Ends the large ear badge.
          ), // Ends the ear badge placement.
          Positioned(
            // Places the smaller chat badge over the ear badge's lower-right edge.
            left: 110 * scale, // Offsets the chat circle to the right of the ear circle.
            top:
                55 *
                scale, // Lowers the chat circle to match the supplied design.
            width: 68 * scale, // Scales the chat badge's circular diameter.
            height: 68 * scale, // Keeps the chat badge circular.
            child: DecoratedBox(
              // Draws the muted mint circle behind the chat artwork.
              decoration: BoxDecoration(
                // Defines the chat badge's color and circular shape.
                color: AppColors.darkGreen.withAlpha(
                  45,
                ), // Creates a soft green tint using the shared palette.
                shape: BoxShape.circle, // Makes the chat badge a circle.
              ), // Ends the chat badge decoration.
              child: Center(
                // Centers the chat SVG inside its background.
                child: SvgPicture.asset(
                  // Renders the existing chat illustration.
                  AppAssets.chatIcon, // Loads the chat asset registered in AppAssets.
                  width: 30 * scale, // Scales the chat artwork with its badge.
                  semanticsLabel: 'Bilingual chat', // Describes the chat artwork to screen readers.
                ), // Ends the chat SVG.
              ), // Ends the centered chat image.
            ), // Ends the smaller chat badge.
          ), // Ends the chat badge placement.
        ], // Ends the icon badge layers.
      ), // Ends the overlapping icon layout.
    ); // Ends the sized icon cluster.
  } // Ends the widget build method.
} // Ends the bilingual chat icon widget.
