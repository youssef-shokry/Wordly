import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/translation/domain/entities/translation_language.dart';
import '../../features/translation/presentation/cubit/translation_cubit.dart';
import '../../features/translation/presentation/services/translation_speech_service.dart';
import '../../features/translation/presentation/state/translation_state.dart';
import '../../features/translation/presentation/widgets/missing_translation_models_panel.dart';
import '../../models/language.dart';
import '../../presentation/utils/app_colors.dart';
import '../../presentation/widgets/translation_widgets/ready_to_translate_state.dart';
import '../../presentation/widgets/translation_widgets/speaker_language_pair_selector.dart';
import '../../presentation/widgets/translation_widgets/text_translation_input_card.dart';
import '../../presentation/widgets/translation_widgets/translation_result_card.dart';

class TextToTextScreen extends StatefulWidget {
  const TextToTextScreen({super.key});

  @override
  State<TextToTextScreen> createState() => _TextToTextScreenState();
}

class _TextToTextScreenState extends State<TextToTextScreen> {
  static const _maxCharacters = 5000;
  final TextEditingController _textController = TextEditingController();
  late final TranslationSpeechService _speechService;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _speechService = TranslationSpeechService(
      onPlaybackChanged: (isSpeaking) {
        if (mounted) setState(() => _isSpeaking = isSpeaking);
      },
    );
  }

  static final List<Language> _languages = TranslationLanguage.supported
      .map(
        (language) => Language(
          code: language.code.toUpperCase(),
          name: language.name,
          nativeName: language.nativeName,
        ),
      )
      .toList(growable: false);

  @override
  void dispose() {
    _textController.dispose();
    unawaited(_speechService.dispose());
    super.dispose();
  }

  Future<void> _toggleSpeech(String text, String languageCode) async {
    if (_isSpeaking) {
      await _speechService.stop();
      return;
    }
    try {
      await _speechService.speak(text: text, languageCode: languageCode);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Bad state: ', '');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  TranslationLanguage _resolve(Language language) =>
      TranslationLanguage.fromCode(language.code)!;

  Future<void> _pasteText(TranslationCubit cubit) async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text;
    if (text == null || !mounted) return;
    final length = text.length.clamp(0, _maxCharacters).toInt();
    _textController.value = TextEditingValue(
      text: text.substring(0, length),
      selection: TextSelection.collapsed(offset: length),
    );
    cubit.onInputChanged(_textController.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TranslationCubit, TranslationState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
      builder: (context, state) {
        final cubit = context.read<TranslationCubit>();
        final targetLanguage = state.target;
        final isBusy =
            state.phase == TranslationPhase.checkingModels ||
            state.phase == TranslationPhase.downloadingModels ||
            state.phase == TranslationPhase.translating;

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
                        source: state.source.toLanguage(),
                        target: state.target.toLanguage(),
                        languages: _languages,
                        onSourceChanged: (language) =>
                            cubit.selectSourceLanguage(_resolve(language)),
                        onTargetChanged: (language) =>
                            cubit.selectTargetLanguage(_resolve(language)),
                        onSwap: cubit.swapLanguages,
                        sourceSpeakerLabel: 'FROM',
                        targetSpeakerLabel: 'TO',
                        speakerLabelColor: AppColors.darkGrey,
                        showSpeakerLabelPill: false,
                      ),
                      const SizedBox(height: 14),
                      TextTranslationInputCard(
                        controller: _textController,
                        sourceName: state.source.name,
                        maxCharacters: _maxCharacters,
                        onPaste: () => _pasteText(cubit),
                        onListenSource: () => _toggleSpeech(
                          _textController.text,
                          state.source.code,
                        ),
                        isSpeaking: _isSpeaking,
                        onClear: () {
                          _textController.clear();
                          cubit.onInputChanged('');
                          cubit.clearTranslation();
                        },
                        onTranslate: cubit.translateText,
                        onChanged: cubit.onInputChanged,
                        isBusy: isBusy,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (state.phase == TranslationPhase.modelsMissing ||
                  state.phase == TranslationPhase.downloadingModels ||
                  (state.phase == TranslationPhase.error &&
                      state.missingModels.isNotEmpty))
                SliverToBoxAdapter(
                  child: MissingTranslationModelsPanel(
                    languages: state.missingModels,
                    isDownloading:
                        state.phase == TranslationPhase.downloadingModels,
                    onDownload: cubit.downloadMissingModels,
                  ),
                ),
              if (isBusy)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.electricBlue,
                    backgroundColor: AppColors.paleBlue,
                  ),
                ),
              if (state.translatedText case final translatedText?)
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 20, top: 8),
                  sliver: SliverToBoxAdapter(
                    child: TranslationResultCard(
                      targetLanguage: targetLanguage.name,
                      targetNativeName: targetLanguage.nativeName,
                      translatedText: translatedText,
                      isRtl: targetLanguage.code == 'ar',
                      isSpeaking: _isSpeaking,
                      onListen: () =>
                          _toggleSpeech(translatedText, targetLanguage.code),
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
      },
    );
  }
}

extension on TranslationLanguage {
  Language toLanguage() =>
      Language(code: code.toUpperCase(), name: name, nativeName: nativeName);
}
