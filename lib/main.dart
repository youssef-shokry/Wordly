import 'package:depi_final_project/screens/favourites_screen.dart';
import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/splash_screen.dart'; // The first screen of the app (logo splash).
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';

void main() {
  runApp(const MyApp()); // Starts the app.
}

/// Root of the app. It only sets up MaterialApp and decides
/// which screen opens first (the splash), then the home screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hides the red "DEBUG" banner.
      // The app starts with the splash, then replaces it with the home screen.
      home: SplashScreen(nextScreenBuilder: (context) => const HomeShell()),
    );
  }
}

/// The main frame of the app: app bar + drawer + the screen selected from the drawer.
/// This is the old MyApp body, moved here so the splash can open it.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0; // Index of the screen currently selected from the drawer.

  // Screens in the same order as the drawer items.
  final _screens = const [
    TranslationMainScreen(),
    FavouritesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WordlyAppbarWidget(), // Top bar with the Wordly logo.
      drawer: WordlyDrawer(
        selectedIndex: _index, // Tells the drawer which item to highlight.
        onSelect: (i) => setState(() => _index = i), // Switches the visible screen.
      ),
      // IndexedStack keeps all screens alive, so each one keeps its state when you switch.
      body: IndexedStack(index: _index, children: _screens),
    );
  }
}
