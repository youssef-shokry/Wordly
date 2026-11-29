import 'package:flutter/material.dart';

import '../../models/language.dart';
import '../../presentation/utils/app_colors.dart';
import '../../presentation/utils/app_languages.dart';
import '../../presentation/utils/app_styles.dart';
import '../../presentation/widgets/custom_widgets/custom_button.dart';
import '../../presentation/widgets/custom_widgets/custom_text_filed.dart';
import '../../presentation/widgets/translation_widgets/speaker_language_pair_selector.dart';
import '../../presentation/widgets/translation_widgets/translation_result_card.dart';

class TextToTextScreen extends StatefulWidget {
  const TextToTextScreen({super.key});

  @override
  State<TextToTextScreen> createState() => _TextToTextScreenState();
}

class _TextToTextScreenState extends State<TextToTextScreen> {
  final TextEditingController _textController = TextEditingController();
  Language _source = AppLanguages.english;
  Language _target = AppLanguages.arabic;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onSourceChanged(Language value) {
    setState(() {
      if (value.code == _target.code) _target = _source;
      _source = value;
    });
  }

  void _onTargetChanged(Language value) {
    setState(() {
      if (value.code == _source.code) _source = _target;
      _target = value;
    });
  }

  void _swapLanguages() {
    setState(() {
      final previousSource = _source;
      _source = _target;
      _target = previousSource;
    });
  }

  void _translate() {
    if (_textController.text.trim().isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Translation service is not connected yet.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.lightBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpeakerLanguagePairSelector(
              source: _source,
              target: _target,
              languages: AppLanguages.supportedLanguages,
              onSourceChanged: _onSourceChanged,
              onTargetChanged: _onTargetChanged,
              onSwap: _swapLanguages,
              sourceSpeakerLabel: 'FROM',
              targetSpeakerLabel: 'TO',
              speakerLabelColor: AppColors.darkGrey,
              showSpeakerLabelPill: false,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              hintText: 'Enter text to translate...',
              prefixIcon: Icons.edit_note_rounded,
              controller: _textController,
              minLines: 5,
              maxLines: 8,
              fillColor: AppColors.white,
            ),
            const SizedBox(height: 12),
            CustomButton(
              textButton: 'Translate',
              font: AppStyles.blackInterSemiBoldWhite14,
              backGroundColor: AppColors.darkBlue,
              onPressed: _translate,
            ),
            const SizedBox(height: 14),
            const TranslationResultCard(),
          ],
        ),
      ),
    );
  }
}
