import 'package:depi_final_project/firebase_options.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/screens/auth_screens/login_screen.dart';
import 'package:depi_final_project/screens/favourites_screen.dart';
import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:depi_final_project/services/profile_photo_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  ProfilePhotoService.instance.init(); // loads the saved profile photo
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
      // Follows the Firebase session: signed in -> app, signed out -> login.
      // Logging in/out (or restarting the app) switches screens by itself.
      home: StreamBuilder<User?>(
        stream: AuthService.instance.authStateChanges,
        initialData: AuthService.instance.currentUser,
        builder: (context, snapshot) => snapshot.data != null
            ? const MainShell()
            : const LoginScreen(),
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
