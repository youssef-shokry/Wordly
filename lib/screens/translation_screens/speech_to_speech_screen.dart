import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart'; // Provides the language type stored by this screen.
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Provides the pale canvas behind the white cards.
import 'package:flutter/material.dart';

import '../../presentation/widgets/translation/speaker_language_pair_selector.dart';
import '../../presentation/widgets/translation/speech_start_control.dart';
import '../../presentation/widgets/translation/start_bilingual_chat_card.dart'; // Provides stateful screen and scrolling widgets.
import 'speech_to_speech_session_screen.dart';

class SpeechToSpeechScreen extends StatefulWidget {
  final TranslationFeatureDependencies dependencies;

  // Declares the speech-to-speech tab screen.
  const SpeechToSpeechScreen({
    super.key,
    required this.dependencies,
  }); // Allows the screen to be created as a const widget.

  @override // Implements the required StatefulWidget state factory.
  State<SpeechToSpeechScreen> createState() => _SpeechToSpeechScreenState(); // Creates state for language selections.
} // Ends the screen widget declaration.

class _SpeechToSpeechScreenState extends State<SpeechToSpeechScreen> {
  // Owns the selected language pair.
  static final List<TranslationLanguage> _languages = TranslationLanguage
      .supported
      .where(
        (language) =>
            const {'en', 'ar', 'es', 'de', 'fr'}.contains(language.code),
      )
      .toList(growable: false);
  TranslationLanguage _source = TranslationLanguage.supported.firstWhere(
    (language) => language.code == 'en',
  ); // Starts with English as the source language.
  TranslationLanguage _target = TranslationLanguage.supported.firstWhere(
    (language) => language.code == 'ar',
  ); // Starts with Arabic as the target language.

  void _onSourceChanged(TranslationLanguage value) {
    // Handles a source-language menu selection.
    setState(() {
      // Rebuilds the UI with the new pair.
      if (value.code == _target.code) {
        _target = _source; // Avoids selecting the same language on both sides.
      }
      _source = value; // Saves the newly selected source language.
    }); // Ends the source state update.
  } // Ends the source-selection handler.

  void _onTargetChanged(TranslationLanguage value) {
    // Handles a target-language menu selection.
    setState(() {
      // Rebuilds the UI with the new pair.
      if (value.code == _source.code) {
        _source = _target; // Avoids selecting the same language on both sides.
      }
      _target = value; // Saves the newly selected target language.
    }); // Ends the target state update.
  } // Ends the target-selection handler.

  void _swapLanguages() {
    // Handles a tap on the center swap control.
    setState(() {
      // Rebuilds both cards after exchanging their values.
      final previousSource =
          _source; // Keeps the source value before overwriting it.
      _source = _target; // Moves the target language into the source slot.
      _target = previousSource; // Moves the saved source language into the target slot.
    }); // Ends the pair swap state update.
  } // Ends the swap handler.

  @override // Implements the required State build method.
  Widget build(BuildContext context) {
    // Builds the selector and introductory card in one screen column.
    return ColoredBox(
      // Gives the white cards a subtle page surface behind them.
      color:
          AppColors.lightBg, // Uses the app's existing pale background color.
      child: Column(
        // Keeps the microphone area anchored while the upper content can scroll.
        children: [
          // Divides the screen into scrollable content and bottom controls.
          Expanded(
            // Gives the selector and intro card the space above the microphone control.
            child: SingleChildScrollView(
              // Allows the upper content to scroll on shorter screens.
              padding: const EdgeInsets.only(top: 8, bottom: 12), // Keeps the selector inset and separates it from the screen edges.
              child: Column(
                // Stacks the language selector above the introduction card.
                mainAxisSize: MainAxisSize
                    .min, // Lets the scroll content wrap its children.
                children: [
                  // Starts the scrollable speech-screen sections.
                  SpeakerLanguagePairSelector(
                    // Displays the speaker cards and swap control.
                    source: _source, // Passes the current source-language selection.
                    target: _target, // Passes the current target-language selection.
                    languages: _languages, // Supplies the supported language menu options.
                    onSourceChanged: _onSourceChanged, // Connects source-menu choices to screen state.
                    onTargetChanged: _onTargetChanged, // Connects target-menu choices to screen state.
                    onSwap: _swapLanguages, // Connects the center control to pair swapping.
                  ), // Ends the selector.
                  const SizedBox(
                    height: 12,
                  ), // Separates the selector from the introductory card.
                  StartBilingualChatCard(
                    // Displays the stateless bilingual-chat introduction.
                    sourceLanguageName: _source.name, // Keeps the instruction in sync with the selected source.
                    targetLanguageName: _target.name, // Keeps the instruction in sync with the selected target.
                  ), // Ends the introductory card.
                ], // Ends the scrollable speech-screen sections.
              ), // Ends the content-sized speech layout.
            ), // Ends the scrollable screen body.
          ), // Ends the flexible content area.
          SafeArea(
            // Keeps the microphone control above the device navigation area.
            top: false, // Applies only bottom insets because the control is already below the app bar.
            child: Padding(
              // Adds breathing room around the bottom microphone control.
              padding: const EdgeInsets.only(
                top: 12,
                bottom: 8,
              ), // Separates the control from the card and system gesture area.
              child: Container(
                // Places the microphone control inside its own white card.
                width: double.infinity, // Lets the white card span the available screen width.
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ), // Adds the compact inner spacing shown in the reference.
                decoration: BoxDecoration(
                  // Styles the pinned microphone card surface.
                  color: Colors
                      .white, // Matches the white card shown in the design.
                  borderRadius: BorderRadius.circular(
                    16,
                  ), // Rounds the card corners to match the other speech cards.
                ), // Ends the white microphone card decoration.
                child: SpeechStartControl(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SpeechToSpeechSessionScreen(
                          source: _source,
                          target: _target,
                          dependencies: widget.dependencies,
                        ),
                      ),
                    );
                  },
                ), // Anchors the button and hint together inside the card.
              ), // Ends the white microphone card.
            ), // Ends the microphone control padding.
          ), // Ends the safe bottom area.
        ], // Ends the screen's scrollable and fixed sections.
      ), // Ends the anchored screen layout.
    ); // Ends the speech screen background.
  } // Ends the screen build method.
} // Ends the screen state class.
