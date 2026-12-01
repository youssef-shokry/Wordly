import 'dart:async';

import 'package:depi_final_project/screens/favourites_screen.dart';
import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/translation_cubit.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final applicationDirectory = await getApplicationDocumentsDirectory();
    Hive.init(applicationDirectory.path);
    final preferencesBox = await Hive.openBox<dynamic>(
      'translation_preferences',
    );
    final modelMetadataBox = await Hive.openBox<dynamic>(
      'translation_model_metadata',
    );
    runApp(
      MyApp(
        translationDependencies: TranslationFeatureDependencies(
          preferencesBox: preferencesBox,
          modelMetadataBox: modelMetadataBox,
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

class MyApp extends StatefulWidget {
  final TranslationFeatureDependencies translationDependencies;

  const MyApp({super.key, required this.translationDependencies});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _index = 0;

  late final TranslationCubit _translationCubit;

  @override
  void initState() {
    super.initState();
    _translationCubit = widget.translationDependencies.createCubit()
      ..initialize();
  }

  @override
  void dispose() {
    unawaited(_translationCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: WordlyAppbarWidget(),
        drawer: WordlyDrawer(
          selectedIndex: _index,
          onSelect: (i) => setState(() => _index = i),
        ),
        body: BlocProvider.value(
          value: _translationCubit,
          child: IndexedStack(
            index: _index,
            children: [
              const TranslationMainScreen(),
              const FavouritesScreen(),
              SettingsScreen(
                translationDependencies: widget.translationDependencies,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
