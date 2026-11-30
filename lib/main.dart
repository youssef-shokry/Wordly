import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/screens/auth_screens/sign_in_screen.dart';
import 'package:depi_final_project/screens/favourites_screen.dart';
import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Root of the app. It only sets up MaterialApp and decides the first
/// screen: the login page.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Builder gives a context that sits below MaterialApp,
      // so Navigator.of(context) works inside it.
      home: Builder(
        builder: (context) => SignInScreen(
          // After a successful login, replace the login page with the app so
          // the back button does not return to it.
          onLoginSuccess: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainShell()),
          ),
        ),
      ),
    );
  }
}

/// The signed-in app: app bar + side drawer + the three main screens
/// (Translate, Favourites, Settings). The drawer decides which one shows.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // Index of the screen currently shown: 0 Translate, 1 Favourites, 2 Settings.
  int _selectedScreenIndex = 0;

  // IndexedStack keeps all of them alive, so each screen keeps its state
  // (selected languages, scroll position...) when you switch between them.
  final _screens = const [
    TranslationMainScreen(),
    FavouritesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WordlyAppbarWidget(),
      drawer: WordlyDrawer(
        selectedIndex: _selectedScreenIndex,
        onSelect: (index) => setState(() => _selectedScreenIndex = index),
      ),
      body: IndexedStack(index: _selectedScreenIndex, children: _screens),
    );
  }
}
