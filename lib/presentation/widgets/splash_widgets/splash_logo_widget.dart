import 'package:flutter/material.dart'; // Gives access to Flutter's Material widgets (StatelessWidget, Image, ...).

import '../../utils/app_assets.dart'; // Gives access to the asset paths (we need the splash logo path).

/// Shows the full-color Wordly logo (chat bubbles + "Wordly" text)
/// that appears in the middle of the splash screen.
///
/// It is a separate widget so the splash screen stays short and readable,
/// and so the logo can be reused or resized from one place.
class SplashLogoWidget extends StatelessWidget {
  /// Width of the logo on screen. The height is calculated automatically
  /// from the image ratio so the logo is never stretched.
  final double width;

  const SplashLogoWidget({
    super.key, // Lets Flutter identify this widget in the widget tree.
    this.width = 220, // Default width matches the design (about 55% of a 402px wide screen).
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.splashLogo, // Path of the logo PNG inside the assets folder.
      width: width, // Only the width is set; the height follows the image ratio.
      fit: BoxFit.contain, // Keeps the whole logo visible without cropping.
    );
  }
}
