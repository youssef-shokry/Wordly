import 'package:depi_final_project/models/language.dart';
import 'package:depi_final_project/presentation/utils/app_languages.dart';
import 'package:depi_final_project/presentation/widgets/translation_widgets/speaker_language_pair_selector.dart';
import 'package:flutter/material.dart';

class SpeechToSpeechScreen extends StatefulWidget {
  const SpeechToSpeechScreen({super.key});

  @override
  State<SpeechToSpeechScreen> createState() => _SpeechToSpeechScreenState();
}

class _SpeechToSpeechScreenState extends State<SpeechToSpeechScreen> {
  Language _source = AppLanguages.english;
  Language _target = AppLanguages.arabic;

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 8),
      child: SpeakerLanguagePairSelector(
        source: _source,
        target: _target,
        languages: AppLanguages.supportedLanguages,
        onSourceChanged: _onSourceChanged,
        onTargetChanged: _onTargetChanged,
        onSwap: _swapLanguages,
      ),
    );
  }
}
