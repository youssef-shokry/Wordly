import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/conversation_session.dart';
import '../../domain/entities/conversation_state.dart';
import '../../domain/entities/conversation_turn.dart';
import '../../domain/entities/translation_language.dart';
import '../../domain/services/conversation_services.dart';
import '../../domain/usecases/translation_use_cases.dart';

/// Coordinates offline readiness, alternating turns, translation, and TTS.
class ConversationCubit extends Cubit<ConversationState> {
  final TranslateText translateText;
  final GetTranslationModelStatus getTranslationModelStatus;
  final DownloadTranslationModels downloadTranslationModels;
  final GetTranslationPreferences getTranslationPreferences;
  final ConversationRepository repository;
  final SpeechRecognitionService speechRecognition;
  final SessionAudioRecorder audioRecorder;
  final SpeechSynthesisService speechSynthesis;

  StreamSubscription<SpeechRecognitionEvent>? _speechEvents;
  Timer? _silenceTimer;
  DateTime? _lastVoiceAt;
  bool _heardVoice = false;
  bool _ending = false;
  bool _audioSessionStarted = false;
  int _turnVersion = 0;

  ConversationCubit({
    required this.translateText,
    required this.getTranslationModelStatus,
    required this.downloadTranslationModels,
    required this.getTranslationPreferences,
    required this.repository,
    required this.speechRecognition,
    required this.audioRecorder,
    required this.speechSynthesis,
  }) : super(const ConversationState()) {
    _speechEvents = speechRecognition.events.listen(_onSpeechEvent);
  }

  /// Checks and prepares every offline component, then begins with Speaker A.
  Future<void> prepareAndStart({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) async {
    if (_ending ||
        _audioSessionStarted ||
        (state.phase != ConversationPhase.checkingOfflineSupport &&
            state.phase != ConversationPhase.error)) {
      return;
    }

    emit(
      state.copyWith(
        phase: ConversationPhase.checkingOfflineSupport,
        statusMessage: 'Checking offline support…',
        clearError: true,
      ),
    );

    try {
      if (!await speechRecognition.requestMicrophonePermission()) {
        throw const _ConversationFailure(
          'Microphone permission is needed to start a conversation.',
        );
      }
      if (_ending) return;

      final modelStatuses = await getTranslationModelStatus([source, target]);
      if (_ending) return;
      final missingModels = modelStatuses
          .where((status) => !status.isDownloaded)
          .map((status) => status.language)
          .toList(growable: false);
      if (missingModels.isNotEmpty) {
        emit(
          state.copyWith(
            phase: ConversationPhase.preparingOfflineSupport,
            statusMessage: 'Downloading on-device translation models…',
          ),
        );
        final preferences = await getTranslationPreferences();
        await downloadTranslationModels(
          missingModels,
          wifiOnly: preferences.wifiOnly,
        );
        if (_ending) return;
        final refreshedStatuses = await getTranslationModelStatus([
          source,
          target,
        ]);
        if (refreshedStatuses.any((status) => !status.isDownloaded)) {
          throw const _ConversationFailure(
            'The translation models are not ready for offline use.',
          );
        }
      }

      for (final language in [source, target]) {
        if (_ending) return;
        await _prepareRecognition(language);
      }
      for (final language in [source, target]) {
        if (_ending) return;
        emit(
          state.copyWith(
            phase: ConversationPhase.preparingOfflineSupport,
            statusMessage: 'Preparing the ${language.name} offline voice…',
          ),
        );
        if (!await speechSynthesis.prepareOfflineVoice(language.code)) {
          throw _ConversationFailure(
            'No offline speech voice is available for ${language.name}. Install its voice data in Android settings and retry.',
          );
        }
        if (_ending) return;
      }

      if (_ending) return;
      final sessionId = _newSessionId();
      final audioPath = await audioRecorder.startSession(sessionId);
      _audioSessionStarted = true;
      if (audioPath.isEmpty) {
        throw const _ConversationFailure(
          'The original session audio file could not be created.',
        );
      }
      final session = ConversationSession(
        id: sessionId,
        sourceLanguageCode: source.code,
        targetLanguageCode: target.code,
        startedAt: DateTime.now(),
        originalAudioPath: audioPath,
      );
      await repository.startSession(session);
      if (_ending) return;
      emit(
        state.copyWith(
          phase: ConversationPhase.pausedReady,
          activeSpeaker: ConversationSpeaker.speakerA,
          statusMessage: 'Ready • Speaker A',
          session: session,
          clearError: true,
        ),
      );
      await _startListening(source);
    } catch (error) {
      if (_ending) return;
      if (_audioSessionStarted) {
        try {
          await audioRecorder.endSession();
        } catch (_) {
          // The retry screen remains available even when file finalization fails.
        }
        _audioSessionStarted = false;
      }
      emit(
        state.copyWith(
          phase: ConversationPhase.error,
          statusMessage: 'Offline setup could not finish.',
          errorMessage: _friendlyError(error),
        ),
      );
    }
  }

  Future<void> _prepareRecognition(TranslationLanguage language) async {
    var status = await speechRecognition.checkOfflineSupport(
      language.recognitionLocale,
    );
    if (status == OfflineRecognitionStatus.unavailable) {
      throw _ConversationFailure(
        'This device has no offline speech recognizer for ${language.name}. Choose another language pair or install an Android on-device speech model.',
      );
    }
    if (status == OfflineRecognitionStatus.downloadable) {
      emit(
        state.copyWith(
          phase: ConversationPhase.preparingOfflineSupport,
          statusMessage:
              'Preparing ${language.name} offline speech model (first use may download it)…',
        ),
      );
      if (!await speechRecognition.prepareOfflineSupport(
        language.recognitionLocale,
      )) {
        throw _ConversationFailure(
          'Could not prepare offline speech recognition for ${language.name}.',
        );
      }
      status = await speechRecognition.checkOfflineSupport(
        language.recognitionLocale,
      );
    }
    if (status != OfflineRecognitionStatus.available) {
      throw _ConversationFailure(
        'Offline speech recognition for ${language.name} is not ready on this device.',
      );
    }
  }

  /// Taps start the next speaker, or finalize the active speaker's turn.
  Future<void> onMicrophoneTap({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) async {
    if (_ending) return;
    switch (state.phase) {
      case ConversationPhase.listening:
        await _finalizeTurn(source: source, target: target);
        break;
      case ConversationPhase.pausedReady:
        final language = _languageFor(state.activeSpeaker, source, target);
        await _startListening(language);
        break;
      case ConversationPhase.error:
        if (!_audioSessionStarted) {
          await prepareAndStart(source: source, target: target);
        }
        break;
      default:
        return;
    }
  }

  /// Replays an existing translated turn without reopening microphone capture.
  Future<void> replayTranslation(ConversationTurn turn) async {
    if (_ending ||
        state.phase != ConversationPhase.pausedReady ||
        turn.translatedText.isEmpty) {
      return;
    }
    final readySpeaker = state.activeSpeaker;
    emit(
      state.copyWith(
        phase: ConversationPhase.speakingTranslation,
        statusMessage: 'Playing translation…',
        clearError: true,
      ),
    );
    String? errorMessage;
    try {
      await speechSynthesis.speakOffline(
        text: turn.translatedText,
        languageCode: turn.targetLanguageCode,
      );
    } catch (error) {
      errorMessage = _friendlyError(error);
    }
    if (_ending) return;
    emit(
      state.copyWith(
        phase: ConversationPhase.pausedReady,
        activeSpeaker: readySpeaker,
        statusMessage: 'Ready • ${readySpeaker.label}',
        errorMessage: errorMessage,
      ),
    );
  }

  Future<void> _startListening(TranslationLanguage language) async {
    if (_ending || !_audioSessionStarted) return;
    _turnVersion++;
    _heardVoice = false;
    _lastVoiceAt = null;
    _silenceTimer?.cancel();
    emit(
      state.copyWith(
        phase: ConversationPhase.listening,
        interimText: '',
        audioLevel: 0,
        statusMessage: 'Listening • ${state.activeSpeaker.label}',
        clearError: true,
      ),
    );
    try {
      await speechRecognition.startListening(language.recognitionLocale);
    } catch (error) {
      if (_ending) return;
      emit(
        state.copyWith(
          phase: ConversationPhase.pausedReady,
          statusMessage: 'Ready • ${state.activeSpeaker.label}',
          errorMessage: _friendlyError(error),
        ),
      );
    }
  }

  Future<void> _finalizeTurn({
    required TranslationLanguage source,
    required TranslationLanguage target,
  }) async {
    if (state.phase != ConversationPhase.listening || _ending) return;
    final turnVersion = _turnVersion;
    final speaker = state.activeSpeaker;
    final inputLanguage = _languageFor(speaker, source, target);
    final outputLanguage = _languageFor(speaker.next, source, target);
    _silenceTimer?.cancel();
    emit(
      state.copyWith(
        phase: ConversationPhase.finalizingTurn,
        statusMessage: 'Finishing ${speaker.label}…',
        audioLevel: 0,
      ),
    );

    String originalText;
    try {
      originalText = (await speechRecognition.stopListening()).trim();
    } catch (error) {
      if (_ending || turnVersion != _turnVersion) return;
      emit(
        state.copyWith(
          phase: ConversationPhase.pausedReady,
          interimText: '',
          statusMessage: 'Ready • ${speaker.label}',
          errorMessage: _friendlyError(error),
        ),
      );
      return;
    }
    if (_ending || turnVersion != _turnVersion) return;

    if (originalText.isEmpty) {
      emit(
        state.copyWith(
          phase: ConversationPhase.pausedReady,
          interimText: '',
          statusMessage: 'No speech detected • ${speaker.label} is ready',
          errorMessage: 'No speech was recognized. Tap the mic to try again.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        phase: ConversationPhase.translating,
        interimText: originalText,
        statusMessage: 'Translating ${speaker.label}…',
      ),
    );
    final sequence = state.turns.length + 1;
    var translatedText = '';
    var turnStatus = 'complete';
    String? translationError;
    try {
      translatedText = await translateText(
        source: inputLanguage,
        target: outputLanguage,
        text: originalText,
      );
    } catch (error) {
      turnStatus = 'translationFailed';
      translationError = _friendlyError(error);
    }
    if (_ending || turnVersion != _turnVersion) return;

    final turn = ConversationTurn(
      id: '${state.session?.id ?? 'session'}-$sequence',
      sequence: sequence,
      speaker: speaker,
      sourceLanguageCode: inputLanguage.code,
      targetLanguageCode: outputLanguage.code,
      originalText: originalText,
      translatedText: translatedText,
      createdAt: DateTime.now(),
      status: turnStatus,
    );
    final turns = List<ConversationTurn>.unmodifiable([...state.turns, turn]);
    emit(
      state.copyWith(
        turns: turns,
        activeSpeaker: speaker.next,
        interimText: '',
        clearError: true,
      ),
    );
    try {
      final sessionId = state.session?.id;
      if (sessionId != null) await repository.saveTurn(sessionId, turn);
    } catch (error) {
      translationError ??= 'The conversation turn could not be saved locally.';
    }
    if (_ending || turnVersion != _turnVersion) return;

    if (translatedText.isEmpty) {
      emit(
        state.copyWith(
          phase: ConversationPhase.pausedReady,
          statusMessage: 'Ready • ${speaker.next.label}',
          errorMessage:
              translationError ?? 'This turn could not be translated.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        phase: ConversationPhase.speakingTranslation,
        statusMessage: 'Speaking translation…',
        errorMessage: translationError,
      ),
    );
    try {
      await speechSynthesis.speakOffline(
        text: translatedText,
        languageCode: outputLanguage.code,
      );
    } catch (error) {
      translationError ??= _friendlyError(error);
    }
    if (_ending || turnVersion != _turnVersion) return;
    emit(
      state.copyWith(
        phase: ConversationPhase.pausedReady,
        statusMessage: 'Ready • ${speaker.next.label}',
        errorMessage: translationError,
      ),
    );
  }

  /// Ends playback and capture, finalizes the original-only file, and saves it.
  Future<void> endSession() async {
    if (_ending || state.phase == ConversationPhase.ended) return;
    _ending = true;
    _turnVersion++;
    _silenceTimer?.cancel();
    emit(
      state.copyWith(
        phase: ConversationPhase.ending,
        statusMessage: 'Saving conversation…',
        interimText: '',
        audioLevel: 0,
      ),
    );
    try {
      await speechSynthesis.stop();
    } catch (_) {
      // Session closing must continue even if playback was already unavailable.
    }
    try {
      await speechRecognition.cancelListening();
    } catch (_) {
      // The recorder is still finalized below if recognition has already stopped.
    }

    final currentSession = state.session;
    var audioPath = currentSession?.originalAudioPath;
    if (_audioSessionStarted) {
      try {
        audioPath = await audioRecorder.endSession();
      } catch (_) {
        // Keep the previously recorded path when the recorder cannot finalize.
      }
      _audioSessionStarted = false;
    }

    if (currentSession != null) {
      final endedSession = currentSession.copyWith(
        endedAt: DateTime.now(),
        originalAudioPath: audioPath,
      );
      try {
        await repository.endSession(endedSession);
      } catch (_) {
        // The route still closes; finalized turns remain in the local box.
      }
      emit(
        state.copyWith(
          phase: ConversationPhase.ended,
          statusMessage: 'Conversation saved',
          session: endedSession,
        ),
      );
    } else {
      emit(
        state.copyWith(
          phase: ConversationPhase.ended,
          statusMessage: 'Conversation closed',
        ),
      );
    }
  }

  void _onSpeechEvent(SpeechRecognitionEvent event) {
    if (_ending) return;
    if (event.type == 'partial' && state.phase == ConversationPhase.listening) {
      emit(state.copyWith(interimText: event.text));
    } else if (event.type == 'audioLevel' &&
        state.phase == ConversationPhase.listening) {
      final level = event.audioLevel.clamp(0.0, 1.0).toDouble();
      emit(state.copyWith(audioLevel: level));
      if (level >= 0.025) {
        _heardVoice = true;
        _lastVoiceAt = DateTime.now();
        _silenceTimer?.cancel();
      } else if (_heardVoice && _lastVoiceAt != null) {
        _silenceTimer ??= Timer(const Duration(milliseconds: 1900), () {
          if (state.phase == ConversationPhase.listening &&
              DateTime.now().difference(_lastVoiceAt!) >=
                  const Duration(milliseconds: 1800)) {
            final source = TranslationLanguage.fromCode(
              state.session?.sourceLanguageCode ?? '',
            );
            final target = TranslationLanguage.fromCode(
              state.session?.targetLanguageCode ?? '',
            );
            if (source != null && target != null) {
              unawaited(_finalizeTurn(source: source, target: target));
            }
          }
        });
      }
    } else if (event.type == 'error' &&
        state.phase == ConversationPhase.listening) {
      unawaited(_pauseAfterRecognitionError(event.message));
    }
  }

  Future<void> _pauseAfterRecognitionError(String? message) async {
    await speechRecognition.cancelListening();
    if (_ending) return;
    emit(
      state.copyWith(
        phase: ConversationPhase.pausedReady,
        interimText: '',
        audioLevel: 0,
        statusMessage: 'Ready • ${state.activeSpeaker.label}',
        errorMessage:
            message ?? 'Speech recognition stopped. Tap the mic to retry.',
      ),
    );
  }

  TranslationLanguage _languageFor(
    ConversationSpeaker speaker,
    TranslationLanguage source,
    TranslationLanguage target,
  ) => speaker == ConversationSpeaker.speakerA ? source : target;

  String _newSessionId() {
    final random = Random.secure();
    final suffix = List.generate(
      6,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    return '${DateTime.now().microsecondsSinceEpoch}-$suffix';
  }

  String _friendlyError(Object error) => error
      .toString()
      .replaceFirst('Bad state: ', '')
      .replaceFirst('PlatformException(', '')
      .replaceAll(RegExp(r'\)$'), '');

  @override
  Future<void> close() async {
    if (!_ending && state.phase != ConversationPhase.ended) {
      await endSession();
    }
    _silenceTimer?.cancel();
    await _speechEvents?.cancel();
    await speechRecognition.dispose();
    await speechSynthesis.dispose();
    return super.close();
  }
}

class _ConversationFailure implements Exception {
  final String message;
  const _ConversationFailure(this.message);
  @override
  String toString() => message;
}
