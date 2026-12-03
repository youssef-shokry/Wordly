import 'dart:async';

import 'package:depi_final_project/features/translation/domain/entities/conversation_state.dart';
import 'package:depi_final_project/features/translation/domain/entities/conversation_turn.dart';
import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/conversation_cubit.dart';
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/translation/speech_session_control_panel.dart';
import 'package:depi_final_project/presentation/widgets/translation/speech_session_header.dart';
import 'package:depi_final_project/presentation/widgets/translation/speech_session_live_transcript_card.dart';
import 'package:depi_final_project/presentation/widgets/translation/speech_session_setup_card.dart';
import 'package:depi_final_project/presentation/widgets/translation/speech_session_utterance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full-screen, session-scoped view for the two-speaker conversation.
class SpeechToSpeechSessionScreen extends StatefulWidget {
  final TranslationLanguage source;
  final TranslationLanguage target;
  final TranslationFeatureDependencies dependencies;

  const SpeechToSpeechSessionScreen({
    super.key,
    required this.source,
    required this.target,
    required this.dependencies,
  });

  @override
  State<SpeechToSpeechSessionScreen> createState() =>
      _SpeechToSpeechSessionScreenState();
}

class _SpeechToSpeechSessionScreenState
    extends State<SpeechToSpeechSessionScreen> {
  late final ConversationCubit _conversation;
  final ScrollController _scrollController = ScrollController();
  var _lastTurnCount = 0;
  var _closing = false;
  var _readyToPop = false;

  @override
  void initState() {
    super.initState();
    _conversation = widget.dependencies.createConversationCubit();
    unawaited(
      _conversation.prepareAndStart(
        source: widget.source,
        target: widget.target,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    unawaited(_conversation.close());
    super.dispose();
  }

  Future<void> _endAndPop() async {
    if (_closing) return;
    _closing = true;
    await _conversation.endSession();
    if (mounted) {
      setState(() => _readyToPop = true);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _scrollToLatest() {
    if (!_scrollController.hasClients) return;
    unawaited(
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      ),
    );
  }

  String _languageName(TranslationLanguage language) =>
      language.name.replaceFirst(' (US)', '');

  String _translationLanguageLabel(ConversationTurn turn) {
    final language = TranslationLanguage.fromCode(turn.targetLanguageCode);
    return 'Wordly Translation • ${language == null ? turn.targetLanguageCode : _languageName(language)}';
  }

  String _timeLabel(BuildContext context, DateTime dateTime) =>
      TimeOfDay.fromDateTime(dateTime).format(context);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConversationCubit>.value(
      value: _conversation,
      child: BlocConsumer<ConversationCubit, ConversationState>(
        listenWhen: (previous, current) =>
            previous.turns.length != current.turns.length,
        listener: (context, state) {
          if (state.turns.length > _lastTurnCount) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _scrollToLatest(),
            );
          }
          _lastTurnCount = state.turns.length;
        },
        builder: (context, state) {
          final isPreparing =
              state.phase == ConversationPhase.checkingOfflineSupport ||
              state.phase == ConversationPhase.preparingOfflineSupport;
          final canUseMic =
              state.phase == ConversationPhase.listening ||
              state.phase == ConversationPhase.pausedReady ||
              (state.phase == ConversationPhase.error && state.session == null);
          final statusLabel = switch (state.phase) {
            ConversationPhase.listening =>
              'LISTENING • ${state.activeSpeaker.label.toUpperCase()}',
            ConversationPhase.pausedReady =>
              'READY • ${state.activeSpeaker.label.toUpperCase()}',
            ConversationPhase.checkingOfflineSupport =>
              'CHECKING OFFLINE SUPPORT',
            ConversationPhase.preparingOfflineSupport =>
              'PREPARING OFFLINE SESSION',
            ConversationPhase.finalizingTurn =>
              'FINISHING ${state.activeSpeaker.label.toUpperCase()}',
            ConversationPhase.translating => 'TRANSLATING',
            ConversationPhase.speakingTranslation => 'PLAYING TRANSLATION',
            ConversationPhase.ending => 'SAVING SESSION',
            ConversationPhase.ended => 'SESSION ENDED',
            ConversationPhase.error => 'SESSION NEEDS ATTENTION',
          };

          return PopScope<Object?>(
            canPop: _readyToPop,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) unawaited(_endAndPop());
            },
            child: Scaffold(
              backgroundColor: AppColors.lightBg,
              body: SafeArea(
                child: Column(
                  children: [
                    SpeechSessionHeader(onBack: _endAndPop),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Column(
                          children: [
                            if (isPreparing ||
                                (state.phase == ConversationPhase.error &&
                                    state.session == null))
                              SpeechSessionSetupCard(
                                message: state.statusMessage,
                                errorMessage: state.errorMessage,
                              )
                            else ...[
                              for (final turn in state.turns) ...[
                                SpeechSessionUtteranceCard(
                                  languageLabel:
                                      '${turn.speaker.label} • ${_languageName(TranslationLanguage.fromCode(turn.sourceLanguageCode) ?? widget.source)}',
                                  text: turn.originalText,
                                  timeLabel: _timeLabel(
                                    context,
                                    turn.createdAt,
                                  ),
                                  isRtl:
                                      (TranslationLanguage.fromCode(
                                                turn.sourceLanguageCode,
                                              ) ??
                                              widget.source)
                                          .isRtl,
                                ),
                                const SizedBox(height: 4),
                                if (turn.translatedText.isNotEmpty)
                                  SpeechSessionUtteranceCard(
                                    languageLabel: _translationLanguageLabel(
                                      turn,
                                    ),
                                    text: turn.translatedText,
                                    isTranslation: true,
                                    isRtl:
                                        (TranslationLanguage.fromCode(
                                                  turn.targetLanguageCode,
                                                ) ??
                                                widget.target)
                                            .isRtl,
                                    onReplay:
                                        state.phase ==
                                            ConversationPhase.pausedReady
                                        ? () => _conversation.replayTranslation(
                                            turn,
                                          )
                                        : null,
                                  ),
                                const SizedBox(height: 12),
                              ],
                              if (state.phase == ConversationPhase.listening ||
                                  state.phase ==
                                      ConversationPhase.finalizingTurn ||
                                  state.phase == ConversationPhase.translating)
                                SpeechSessionLiveTranscriptCard(
                                  speakerLabel:
                                      '${state.activeSpeaker.label} • ${_languageName(state.activeSpeaker == ConversationSpeaker.speakerA ? widget.source : widget.target)}',
                                  transcript: state.interimText.isEmpty
                                      ? 'Listening for speech…'
                                      : state.interimText,
                                  statusLabel:
                                      state.phase == ConversationPhase.listening
                                      ? 'Live Ingestion'
                                      : state.phase ==
                                            ConversationPhase.translating
                                      ? 'Translating'
                                      : 'Finalizing',
                                  waveformHeights: const [8, 16, 20, 12, 16, 8],
                                ),
                              if (state.turns.isEmpty &&
                                  !isPreparing &&
                                  state.phase != ConversationPhase.listening &&
                                  state.phase !=
                                      ConversationPhase.finalizingTurn &&
                                  state.phase != ConversationPhase.translating)
                                SpeechSessionSetupCard(
                                  message: state.statusMessage,
                                  errorMessage: state.errorMessage,
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                        child: SpeechSessionControlPanel(
                          speakerLabel: state.activeSpeaker.label,
                          statusLabel: statusLabel,
                          isListening:
                              state.phase == ConversationPhase.listening,
                          pauseHint: state.phase == ConversationPhase.listening
                              ? 'Tap to Pause'
                              : 'Tap to Resume',
                          onMicrophoneTap: canUseMic
                              ? () => _conversation.onMicrophoneTap(
                                  source: widget.source,
                                  target: widget.target,
                                )
                              : null,
                          onDoubleTap: _endAndPop,
                          errorMessage: state.session == null
                              ? null
                              : state.errorMessage,
                          waveformHeights: _waveformFor(state.audioLevel),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<double> _waveformFor(double audioLevel) {
    final lift = (audioLevel * 16).clamp(0.0, 16.0).toDouble();
    return [6 + lift, 12 + lift, 16 + lift, 10 + lift, 14 + lift, 6 + lift];
  }
}
