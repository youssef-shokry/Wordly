import 'package:depi_final_project/screens/settings_screen.dart';
import 'package:depi_final_project/screens/translation_screens/speech_to_speech_screen.dart';
import 'package:depi_final_project/screens/translation_screens/translation_screens.dart';
import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/widgets/drawer_widgets/drawer.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_appbar_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: WordlyAppbarWidget(),
        drawer: WordlyDrawer(),
        body: TranslationMainScreen(),
      ),
    );
  }
}
