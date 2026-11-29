import 'dart:async'; // Gives access to Timer, used to wait before leaving the splash.

import 'package:flutter/material.dart'; // Gives access to Flutter's Material widgets and Navigator.

import '../presentation/widgets/splash_widgets/splash_body_widget.dart'; // The splash UI (background + logo).

/// The first screen the user sees when the app opens.
///
/// What it does:
/// 1. Shows the Wordly logo on a light background ([SplashBodyWidget]).
/// 2. Waits for [duration].
/// 3. Replaces itself with the screen built by [nextScreenBuilder],
///    so the user cannot press "back" and return to the splash.
class SplashScreen extends StatefulWidget {
  /// Builds the screen that should open after the splash finishes.
  /// It is passed in (instead of hard-coded) so we can later change the
  /// destination, e.g. go to the login screen when the user is signed out.
  final WidgetBuilder nextScreenBuilder;

  /// How long the splash stays on screen before moving on.
  final Duration duration;

  const SplashScreen({
    super.key, // Lets Flutter identify this widget in the widget tree.
    required this.nextScreenBuilder, // The next screen is mandatory.
    this.duration = const Duration(seconds: 2), // Default splash time is 2 seconds.
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState(); // Creates the object that holds the timer.
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer; // Keeps a reference to the timer so we can cancel it if the screen closes early.

  @override
  void initState() {
    super.initState(); // Always call the parent first.
    _timer = Timer(widget.duration, _openNextScreen); // Starts counting; when it ends it opens the next screen.
  }

  /// Moves from the splash to the next screen with a smooth fade.
  void _openNextScreen() {
    if (!mounted) return; // Safety check: do nothing if the splash was already removed from the tree.

    Navigator.of(context).pushReplacement(
      // pushReplacement removes the splash from the back stack.
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreenBuilder(context), // Builds the destination screen.
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child), // Fades the new screen in.
        transitionDuration: const Duration(milliseconds: 400), // Fade length.
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel(); // Stops the timer so it cannot fire after the screen is gone.
    super.dispose(); // Always call the parent last.
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SplashBodyWidget(), // The whole screen is just the splash UI.
    );
  }
}
