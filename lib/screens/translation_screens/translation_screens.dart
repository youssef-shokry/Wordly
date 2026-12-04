import 'package:depi_final_project/screens/translation_screens/speech_to_speech_screen.dart';
import 'package:depi_final_project/features/translation/presentation/pages/text_to_text_screen.dart';
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:flutter/material.dart';

import '../../presentation/widgets/translation/custom_tab_bar.dart';


class TranslationMainScreen extends StatelessWidget {
  final TranslationFeatureDependencies dependencies;

  const TranslationMainScreen({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            CustomTabBar(),
            Expanded(
              child: TabBarView(
                children: [
                  const TextToTextScreen(),
                  SpeechToSpeechScreen(dependencies: dependencies),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
