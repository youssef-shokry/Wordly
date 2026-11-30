import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/language.dart';
import '../../presentation/utils/app_colors.dart';
import '../../presentation/utils/app_languages.dart';
import '../../presentation/widgets/translation_widgets/ready_to_translate_state.dart';
import '../../presentation/widgets/translation_widgets/speaker_language_pair_selector.dart';
import '../../presentation/widgets/translation_widgets/text_translation_input_card.dart';
import '../../presentation/widgets/translation_widgets/translation_result_card.dart';

class TextToTextScreen extends StatefulWidget {
  final String? translatedText;

  const TextToTextScreen({super.key, this.translatedText});

  @override
  State<TextToTextScreen> createState() => _TextToTextScreenState();
}

class _TextToTextScreenState extends State<TextToTextScreen> {
  static const _maxCharacters = 5000;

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

  Future<void> _pasteText() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text;
    if (text == null || !mounted) return;
    final length = text.length.clamp(0, _maxCharacters).toInt();

    _textController.value = TextEditingValue(
      text: text.substring(0, length),
      selection: TextSelection.collapsed(offset: length),
    );
    setState(() {});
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
    final translatedText = widget.translatedText;

    return ColoredBox(
      color: AppColors.lightBg,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(top: 8),
            sliver: SliverToBoxAdapter(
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
                  TextTranslationInputCard(
                    controller: _textController,
                    sourceName: _source.name,
                    maxCharacters: _maxCharacters,
                    onPaste: _pasteText,
                    onClear: () {
                      _textController.clear();
                      setState(() {});
                    },
                    onTranslate: _translate,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
          if (translatedText != null)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 20),
              sliver: SliverToBoxAdapter(
                child: TranslationResultCard(
                  targetLanguage: _target.name,
                  targetNativeName: _target.nativeName,
                  translatedText: translatedText,
                  isRtl: _target.code == 'AR',
                ),
              ),
            )
          else
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 20),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: ReadyToTranslateState(),
              ),
            ),
        ],
      ),
    );
  }
}
