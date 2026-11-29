import 'package:depi_final_project/screens/favourites_screen.dart';
import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _index = 0;
  final _screens = const [
    TranslationMainScreen(),
    FavouritesScreen(),
    SettingsScreen(),
  ];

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
        body: IndexedStack(index: _index, children: _screens),
      ),
    );
  }
}
