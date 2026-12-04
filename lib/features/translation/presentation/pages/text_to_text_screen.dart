import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favorites_cubit.dart';
import '../../../../presentation/widgets/translation/text_to_text_view.dart';
import '../cubit/translation_cubit.dart';
import '../cubit/translation_models_cubit.dart';
import '../cubit/translation_preferences_cubit.dart';
import '../services/translation_speech_service.dart';
import '../state/translation_models_state.dart';
import '../state/translation_preferences_state.dart';
import '../state/translation_state.dart';


/// Connects the Text to Text feature's Cubits to its screen presentation.
class TextToTextScreen extends StatefulWidget {
  const TextToTextScreen({super.key});

  @override
  State<TextToTextScreen> createState() => _TextToTextScreenState();
}

/// Owns text input, speech playback, and the callbacks passed to the view.
class _TextToTextScreenState extends State<TextToTextScreen> {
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

  @override
  void dispose() {
    _textController.dispose();
    unawaited(_speechService.dispose());
    super.dispose();
  }

  /// Starts speech playback or stops it when audio is already playing.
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

  /// Pastes clipboard text, limits its length, and updates translation state.
  Future<void> _pasteText(TranslationCubit cubit) async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text;
    if (text == null || !mounted) return;
    final length = text.length.clamp(0, TextToTextView.maxCharacters).toInt();
    _textController.value = TextEditingValue(
      text: text.substring(0, length),
      selection: TextSelection.collapsed(offset: length),
    );
    cubit.onInputChanged(_textController.text);
  }

  /// Listens for Cubit updates and passes current data and actions to the view.
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TranslationPreferencesCubit, TranslationPreferencesState>(
          listenWhen: (previous, current) =>
              previous.source != current.source ||
              previous.target != current.target,
          listener: (context, state) {
            context.read<TranslationModelsCubit>().check([
              state.source,
              state.target,
            ]);
            context.read<TranslationCubit>().clearTranslation();
          },
        ),
        BlocListener<TranslationPreferencesCubit, TranslationPreferencesState>(
          listenWhen: (previous, current) =>
              current.errorMessage != null &&
              current.errorMessage != previous.errorMessage,
          listener: (context, state) =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        ),
        BlocListener<TranslationModelsCubit, TranslationModelsState>(
          listenWhen: (previous, current) =>
              current.errorMessage != null &&
              current.errorMessage != previous.errorMessage,
          listener: (context, state) =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        ),
      ],
      child:
          BlocBuilder<TranslationPreferencesCubit, TranslationPreferencesState>(
            builder: (context, preferences) =>
                BlocBuilder<TranslationModelsCubit, TranslationModelsState>(
                  builder: (context, models) =>
                      BlocConsumer<TranslationCubit, TranslationState>(
                        listenWhen: (previous, current) =>
                            current.errorMessage != null &&
                            current.errorMessage != previous.errorMessage,
                        listener: (context, state) =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(state.errorMessage!)),
                            ),
                        builder: (context, state) {
                          final favorites = context.watch<FavoritesCubit>();
                          final translator = context.read<TranslationCubit>();
                          final modelManager = context
                              .read<TranslationModelsCubit>();
                          final preferencesManager = context
                              .read<TranslationPreferencesCubit>();

                          return TextToTextView(
                            preferences: preferences,
                            models: models,
                            translation: state,
                            controller: _textController,
                            isSpeaking: _isSpeaking,
                            onPaste: () => _pasteText(translator),
                            onListenSource: () => _toggleSpeech(
                              _textController.text,
                              preferences.source.code,
                            ),
                            onClear: () {
                              _textController.clear();
                              translator.onInputChanged('');
                              translator.clearTranslation();
                            },
                            onTranslate: () {
                              if (models.missing.isNotEmpty ||
                                  models.phase ==
                                      TranslationModelsPhase.checking ||
                                  models.phase ==
                                      TranslationModelsPhase.downloading ||
                                  state.phase == TranslationPhase.translating) {
                                return;
                              }
                              translator.translateText(
                                source: preferences.source,
                                target: preferences.target,
                              );
                            },
                            onChanged: translator.onInputChanged,
                            onSourceChanged:
                                preferencesManager.selectSourceLanguage,
                            onTargetChanged:
                                preferencesManager.selectTargetLanguage,
                            onSwap: preferencesManager.swapLanguages,
                            onDownload: () => modelManager.downloadMissing(
                              wifiOnly: preferences.wifiOnly,
                            ),
                            onListenTranslation: (text) =>
                                _toggleSpeech(text, preferences.target.code),
                            isFavorite:
                                state.translatedText != null &&
                                favorites.isFavorite(
                                  sourceCode: preferences.source.code,
                                  targetCode: preferences.target.code,
                                  sourceText: state.inputText,
                                ),
                            onFavoriteChanged: (_) {
                              final translated = state.translatedText;
                              if (translated == null) return;
                              favorites.toggle(
                                sourceCode: preferences.source.code,
                                targetCode: preferences.target.code,
                                sourceText: state.inputText,
                                translatedText: translated,
                              );
                            },
                          );
                        },
                      ),
                ),
          ),
    );
  }
}
