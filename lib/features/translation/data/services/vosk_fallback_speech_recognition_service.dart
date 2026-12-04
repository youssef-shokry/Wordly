import 'dart:async';
import 'dart:convert';

import 'package:vosk_flutter_service/vosk_flutter_service.dart';

import '../../domain/services/conversation_services.dart';
import 'android_conversation_audio_service.dart';

/// Uses ML Kit where it is available and a downloaded Vosk model otherwise.
///
/// Vosk models are stored on-device and continue to work without a network after
/// their first download. Only one Vosk model is loaded in memory at a time.
class VoskFallbackSpeechRecognitionService implements SpeechRecognitionService {
  final AndroidConversationAudioService audio;
  final ModelLoader _modelLoader = ModelLoader();
  final VoskFlutterPlugin _vosk = VoskFlutterPlugin.instance();
  final StreamController<SpeechRecognitionEvent> _events =
      StreamController<SpeechRecognitionEvent>.broadcast();
  late final StreamSubscription<SpeechRecognitionEvent> _audioEvents;

  final Set<String> _voskLocales = {};
  final List<String> _finalSegments = [];
  Future<void> _audioQueue = Future<void>.value();
  Recognizer? _activeRecognizer;
  Model? _activeModel;
  String? _activeLocale;
  String _partialText = '';
  var _disposed = false;

  VoskFallbackSpeechRecognitionService({required this.audio}) {
    _audioEvents = audio.events.listen(_onAudioEvent);
  }

  @override
  Stream<SpeechRecognitionEvent> get events => _events.stream;

  @override
  Future<bool> requestMicrophonePermission() =>
      audio.requestMicrophonePermission();

  @override
  Future<OfflineRecognitionStatus> checkOfflineSupport(String locale) async {
    try {
      final platformStatus = await audio.checkOfflineSupport(locale);
      if (platformStatus != OfflineRecognitionStatus.unavailable) {
        _voskLocales.remove(locale);
        return platformStatus;
      }
    } catch (_) {
      // ML Kit being unavailable is expected on older or unsupported devices.
    }

    final model = _modelForLocale(locale);
    if (model == null) return OfflineRecognitionStatus.unavailable;
    _voskLocales.add(locale);
    return await _modelLoader.isModelAlreadyLoaded(model.name)
        ? OfflineRecognitionStatus.available
        : OfflineRecognitionStatus.downloadable;
  }

  @override
  Future<bool> prepareOfflineSupport(String locale) async {
    try {
      final platformStatus = await audio.checkOfflineSupport(locale);
      if (platformStatus != OfflineRecognitionStatus.unavailable &&
          await audio.prepareOfflineSupport(locale)) {
        _voskLocales.remove(locale);
        return true;
      }
    } catch (_) {
      // Fall back to the app-managed model when the system recognizer is absent.
    }

    final model = _modelForLocale(locale);
    if (model == null) return false;
    _voskLocales.add(locale);
    try {
      await _modelLoader.loadFromNetwork(model.url);
      return await _modelLoader.isModelAlreadyLoaded(model.name);
    } catch (error) {
      _events.add(
        SpeechRecognitionEvent(
          type: 'downloadError',
          message:
              'Could not download the ${model.label} offline speech model: $error',
        ),
      );
      return false;
    }
  }

  @override
  Future<void> startListening(String locale) async {
    if (_disposed) throw StateError('Speech recognition has been closed.');
    final useVosk = _voskLocales.contains(locale);
    await _releaseVosk();
    _activeLocale = useVosk ? locale : null;
    _finalSegments.clear();
    _partialText = '';
    _audioQueue = Future<void>.value();

    if (useVosk) {
      final modelSpec = _modelForLocale(locale);
      if (modelSpec == null) {
        throw StateError('No offline model is configured for $locale.');
      }
      final modelPath = await _modelLoader.modelPath(modelSpec.name);
      _activeModel = await _vosk.createModel(modelPath);
      _activeRecognizer = await _vosk.createRecognizer(
        model: _activeModel!,
        sampleRate: 16000,
      );
    }

    try {
      await audio.startListening(locale, useVosk: useVosk);
    } catch (_) {
      await _releaseVosk();
      rethrow;
    }
  }

  @override
  Future<String> stopListening() async {
    final locale = _activeLocale;
    final recognizer = _activeRecognizer;
    if (locale == null || recognizer == null) return audio.stopListening();

    await audio.stopListening();
    await _audioQueue;
    final finalText = _textFromJson(await recognizer.getFinalResult(), 'text');
    if (finalText.isNotEmpty) _finalSegments.add(finalText);
    final transcript = _joinedFinalText;
    await _releaseVosk();
    return transcript;
  }

  @override
  Future<void> cancelListening() async {
    await audio.cancelListening();
    await _audioQueue;
    await _releaseVosk();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _audioEvents.cancel();
    await _releaseVosk();
    _modelLoader.httpClient.close();
    await audio.dispose();
    await _events.close();
  }

  void _onAudioEvent(SpeechRecognitionEvent event) {
    final recognizer = _activeRecognizer;
    if (event.type == 'audioChunk' && recognizer != null) {
      final bytes = event.pcmChunk;
      if (bytes == null || bytes.isEmpty) return;
      _audioQueue = _audioQueue.then((_) async {
        if (!identical(_activeRecognizer, recognizer)) return;
        try {
          final completed = await recognizer.acceptWaveformBytes(bytes);
          final result = completed
              ? await recognizer.getResult()
              : await recognizer.getPartialResult();
          if (completed) {
            final text = _textFromJson(result, 'text');
            if (text.isNotEmpty) _finalSegments.add(text);
            _partialText = '';
          } else {
            _partialText = _textFromJson(result, 'partial');
          }
          _emitTranscript();
        } catch (error) {
          _events.add(
            SpeechRecognitionEvent(type: 'error', message: error.toString()),
          );
        }
      });
      return;
    }

    if (event.type != 'audioChunk' || recognizer == null) {
      _events.add(event);
    }
  }

  void _emitTranscript() {
    final text = [
      _joinedFinalText,
      _partialText,
    ].where((segment) => segment.isNotEmpty).join(' ');
    _events.add(SpeechRecognitionEvent(type: 'partial', text: text));
  }

  String get _joinedFinalText => _finalSegments.join(' ').trim();

  String _textFromJson(String value, String key) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) {
        return decoded[key]?.toString().trim() ?? '';
      }
    } on FormatException {
      return '';
    }
    return '';
  }

  Future<void> _releaseVosk() async {
    final recognizer = _activeRecognizer;
    _activeRecognizer = null;
    _activeLocale = null;
    if (recognizer != null) await recognizer.dispose();
    final model = _activeModel;
    _activeModel = null;
    model?.dispose();
  }

  static _OfflineModel? _modelForLocale(String locale) {
    final languageCode = locale.split('-').first.toLowerCase();
    return switch (languageCode) {
      'en' => const _OfflineModel(
        name: 'vosk-model-small-en-us-0.15',
        url: 'https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip',
        label: 'English (US)',
      ),
      'ar' => const _OfflineModel(
        name: 'vosk-model-ar-mgb2-0.4',
        url: 'https://alphacephei.com/vosk/models/vosk-model-ar-mgb2-0.4.zip',
        label: 'Arabic',
      ),
      'es' => const _OfflineModel(
        name: 'vosk-model-small-es-0.42',
        url: 'https://alphacephei.com/vosk/models/vosk-model-small-es-0.42.zip',
        label: 'Spanish',
      ),
      'de' => const _OfflineModel(
        name: 'vosk-model-small-de-0.15',
        url: 'https://alphacephei.com/vosk/models/vosk-model-small-de-0.15.zip',
        label: 'German',
      ),
      'fr' => const _OfflineModel(
        name: 'vosk-model-small-fr-0.22',
        url: 'https://alphacephei.com/vosk/models/vosk-model-small-fr-0.22.zip',
        label: 'French',
      ),
      _ => null,
    };
  }
}

class _OfflineModel {
  final String name;
  final String url;
  final String label;

  const _OfflineModel({
    required this.name,
    required this.url,
    required this.label,
  });
}
