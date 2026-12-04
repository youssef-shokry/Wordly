
import 'dart:async';

import 'package:depi_final_project/features/translation/presentation/cubit/favorites_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/translation_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/translation_models_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/translation_preferences_cubit.dart';
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  ProfilePhotoService.instance.init();

  try {
    final applicationDirectory = await getApplicationDocumentsDirectory();

    Hive.init(applicationDirectory.path);

    final preferencesBox = await Hive.openBox<dynamic>(
      'translation_preferences',
    );

    final modelMetadataBox = await Hive.openBox<dynamic>(
      'translation_model_metadata',
    );

    final favoritesBox = await Hive.openBox<dynamic>(
      'translation_favorites',
    );

    final conversationBox = await Hive.openBox<dynamic>(
      'conversation_sessions',
    );

    runApp(
      MyApp(
        translationDependencies: TranslationFeatureDependencies(
          preferencesBox: preferencesBox,
          modelMetadataBox: modelMetadataBox,
          favoritesBox: favoritesBox,
          currentUid: () => AuthService.instance.currentUser?.uid,
          conversationBox: conversationBox,
        ),
      ),
    );
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Wordly could not start local translation storage. Restart the app and try again.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Initializes translation services and routes users from login to the app.
class MyApp extends StatefulWidget {
  final TranslationFeatureDependencies translationDependencies;

  const MyApp({
    super.key,
    required this.translationDependencies,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final TranslationCubit _translationCubit;
  late final TranslationModelsCubit _modelsCubit;
  late final TranslationPreferencesCubit _preferencesCubit;
  late final FavoritesCubit _favoritesCubit;

  StreamSubscription<User?>? _authSubscription;
  String? _lastUid;

  @override
  void initState() {
    super.initState();

    _translationCubit =
        widget.translationDependencies.createTranslationCubit();

    _modelsCubit = widget.translationDependencies.createModelsCubit();

    _preferencesCubit =
        widget.translationDependencies.createPreferencesCubit();

    _favoritesCubit =
        widget.translationDependencies.createFavoritesCubit()..load();

    // Each account has its own favorites: reload whenever the user changes.
    _lastUid = AuthService.instance.currentUser?.uid;

    _authSubscription = AuthService.instance.authStateChanges.listen((user) {
      if (user?.uid == _lastUid) return;

      _lastUid = user?.uid;
      _favoritesCubit.reloadForAccount();
    });

    _initializeTranslation();
  }

  Future<void> _initializeTranslation() async {
    await _preferencesCubit.initialize();

    final preferences = _preferencesCubit.state;

    await _modelsCubit.check([
      preferences.source,
      preferences.target,
    ]);
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel() ?? Future<void>.value());

    unawaited(_translationCubit.close());
    unawaited(_modelsCubit.close());
    unawaited(_preferencesCubit.close());
    unawaited(_favoritesCubit.close());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _translationCubit),
        BlocProvider.value(value: _modelsCubit),
        BlocProvider.value(value: _preferencesCubit),
        BlocProvider.value(value: _favoritesCubit),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // Follows the Firebase session: signed in -> app, signed out -> login.
        home: StreamBuilder<User?>(
          stream: AuthService.instance.authStateChanges,
          initialData: AuthService.instance.currentUser,
          builder: (context, snapshot) => snapshot.data != null
              ? MainShell(
                  translationDependencies: widget.translationDependencies,
                )
              : const LoginScreen(),
        ),
      ),
    );
  }
}

/// Shows the signed-in translation, favourites, and settings screens.
class MainShell extends StatefulWidget {
  final TranslationFeatureDependencies translationDependencies;

  const MainShell({
    super.key,
    required this.translationDependencies,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedScreenIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WordlyAppbarWidget(),
      drawer: WordlyDrawer(
        selectedIndex: _selectedScreenIndex,
        onSelect: (index) => setState(() => _selectedScreenIndex = index),
      ),
      body: IndexedStack(
        index: _selectedScreenIndex,
        children: [
          TranslationMainScreen(
            dependencies: widget.translationDependencies,
          ),
          const FavouritesScreen(),
          SettingsScreen(
            translationDependencies: widget.translationDependencies,
          ),
        ],
      ),
    );
  }
}
