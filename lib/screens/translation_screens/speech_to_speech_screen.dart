import 'package:depi_final_project/models/language.dart'; // Provides the language type stored by this screen.
import 'package:depi_final_project/presentation/utils/app_languages.dart'; // Provides the default and supported languages.
import 'package:depi_final_project/presentation/widgets/translation_widgets/speaker_language_pair_selector.dart'; // Provides the speech language UI.
import 'package:flutter/material.dart'; // Provides stateful screen and scrolling widgets.

class SpeechToSpeechScreen extends StatefulWidget { // Declares the speech-to-speech tab screen.
  const SpeechToSpeechScreen({super.key}); // Allows the screen to be created as a const widget.

  @override // Implements the required StatefulWidget state factory.
  State<SpeechToSpeechScreen> createState() => _SpeechToSpeechScreenState(); // Creates state for language selections.
} // Ends the screen widget declaration.

class _SpeechToSpeechScreenState extends State<SpeechToSpeechScreen> { // Owns the selected language pair.
  Language _source = AppLanguages.english; // Starts with English as the source language.
  Language _target = AppLanguages.arabic; // Starts with Arabic as the target language.

  void _onSourceChanged(Language value) { // Handles a source-language menu selection.
    setState(() { // Rebuilds the UI with the new pair.
      if (value.code == _target.code) _target = _source; // Avoids selecting the same language on both sides.
      _source = value; // Saves the newly selected source language.
    }); // Ends the source state update.
  } // Ends the source-selection handler.

  void _onTargetChanged(Language value) { // Handles a target-language menu selection.
    setState(() { // Rebuilds the UI with the new pair.
      if (value.code == _source.code) _source = _target; // Avoids selecting the same language on both sides.
      _target = value; // Saves the newly selected target language.
    }); // Ends the target state update.
  } // Ends the target-selection handler.

  void _swapLanguages() { // Handles a tap on the center swap control.
    setState(() { // Rebuilds both cards after exchanging their values.
      final previousSource = _source; // Keeps the source value before overwriting it.
      _source = _target; // Moves the target language into the source slot.
      _target = previousSource; // Moves the saved source language into the target slot.
    }); // Ends the pair swap state update.
  } // Ends the swap handler.

  @override // Implements the required State build method.
  Widget build(BuildContext context) { // Builds the screen's language selector.
    return SingleChildScrollView( // Allows the selector to remain reachable on short screens.
      padding: const EdgeInsets.only(top: 8), // Preserves the small gap below the tab bar.
      child: SpeakerLanguagePairSelector( // Displays the speaker cards and swap control.
        source: _source, // Passes the current source-language selection.
        target: _target, // Passes the current target-language selection.
        languages: AppLanguages.supportedLanguages, // Supplies the supported language menu options.
        onSourceChanged: _onSourceChanged, // Connects source-menu choices to screen state.
        onTargetChanged: _onTargetChanged, // Connects target-menu choices to screen state.
        onSwap: _swapLanguages, // Connects the center control to pair swapping.
      ), // Ends the selector.
    ); // Ends the scrollable screen body.
  } // Ends the screen build method.
} // Ends the screen state class.
