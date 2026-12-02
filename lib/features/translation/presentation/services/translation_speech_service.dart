import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks translated text, preferring ML Kit GenAI TTS when available.
/// Android falls back to its native TTS API; iOS uses the Flutter TTS plugin.
class TranslationSpeechService {
  static const _mlKitChannel = MethodChannel('wordly/genai_tts');

  final FlutterTts _platformTts = FlutterTts();
  final ValueChanged<bool>? onPlaybackChanged;
  int _operation = 0;

  /// Registers platform callbacks that report whether audio is playing.
  TranslationSpeechService({this.onPlaybackChanged}) {
    _platformTts.setStartHandler(() => onPlaybackChanged?.call(true));
    _platformTts.setCompletionHandler(() => onPlaybackChanged?.call(false));
    _platformTts.setCancelHandler(() => onPlaybackChanged?.call(false));
    _platformTts.setErrorHandler((_) => onPlaybackChanged?.call(false));
  }

  /// Speaks text with Android's ML Kit path or the platform TTS plugin.
  Future<void> speak({
    required String text,
    required String languageCode,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final operation = ++_operation;
    onPlaybackChanged?.call(true);
    try {
      if (Platform.isAndroid) {
        try {
          await _mlKitChannel.invokeMethod<bool>('speak', {
            'text': cleanText,
            'languageCode': languageCode,
          });
          return;
        } on PlatformException catch (error) {
          if (error.code == 'stopped') return;
          rethrow;
        }
      }

      final languageResult = await _setAvailableLocale(languageCode);
      if (operation != _operation) return;
      if (!languageResult) {
        throw StateError('No speech voice is available for $languageCode.');
      }
      await _platformTts.awaitSpeakCompletion(true);
      if (operation != _operation) return;
      final result = await _platformTts.speak(cleanText);
      if (result != 1 && result != true) {
        throw StateError('The device could not start speech playback.');
      }
    } catch (_) {
      if (operation == _operation) onPlaybackChanged?.call(false);
      rethrow;
    } finally {
      if (operation == _operation) onPlaybackChanged?.call(false);
    }
  }

  /// Tries common locale variants until the platform finds an installed voice.
  Future<bool> _setAvailableLocale(String languageCode) async {
    final baseCode = languageCode.toLowerCase().split('-').first;
    final candidates = <String>{_platformLocale(baseCode), baseCode};
    if (baseCode == 'ar') candidates.add('ar-EG');
    if (baseCode == 'en') candidates.add('en-GB');
    if (baseCode == 'es') candidates.add('es-MX');
    if (baseCode == 'fr') candidates.add('fr-CA');

    for (final locale in candidates) {
      final result = await _platformTts.setLanguage(locale);
      if (result == 1 || result == true) return true;
    }
    return false;
  }

  /// Stops the active speech engine and resets playback state.
  Future<void> stop() async {
    _operation++;
    if (Platform.isAndroid) {
      try {
        await _mlKitChannel.invokeMethod<void>('stop');
      } on PlatformException {
        // The native synthesizers may not be initialized.
      } on MissingPluginException {
        // No Android speech channel exists in widget tests.
      }
    } else {
      try {
        await _platformTts.stop();
      } on MissingPluginException {
        // Widget tests and platforms without a registered speech engine.
      }
    }
    onPlaybackChanged?.call(false);
  }

  /// Stops playback before the screen releases this service.
  Future<void> dispose() async {
    await stop();
  }

  /// Maps language codes to commonly available platform locale identifiers.
  String _platformLocale(String code) => switch (code.toLowerCase()) {
    'ar' => 'ar-SA',
    'en' => 'en-US',
    'zh' => 'zh-CN',
    'fa' => 'fa-IR',
    'he' => 'he-IL',
    'no' => 'nb-NO',
    'pt' => 'pt-BR',
    _ => code,
  };
}
