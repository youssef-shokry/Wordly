import 'package:flutter/material.dart'; // Gives access to Flutter's Material widgets (Center, Container, ...).

import '../../utils/app_colors.dart'; // Gives access to the app colors (we need the light background).
import 'splash_logo_widget.dart'; // The logo that is shown in the middle of the splash.

/// The visual content of the splash screen:
/// a full-screen light background with the logo centered on it.
///
/// It only draws the UI. The timer and navigation live in [SplashScreen],
/// so this widget stays simple and easy to test or change.
class SplashBodyWidget extends StatelessWidget {
  const SplashBodyWidget({super.key}); // No inputs needed, the splash always looks the same.

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // Takes the full screen width.
      height: double.infinity, // Takes the full screen height.
      color: AppColors.lightBg, // Light lavender background (#FAF8FF) from the design.
      child: const Center(
        child: SplashLogoWidget(), // Puts the logo exactly in the middle of the screen.
      ),
    );
  }
}
