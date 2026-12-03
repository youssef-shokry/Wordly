import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

import 'speech_session_waveform.dart';

/// Pinned listening status and microphone control for an active session.
class SpeechSessionControlPanel extends StatelessWidget {
  final String speakerLabel;
  final String? statusLabel;
  final bool isListening;
  final String pauseHint;
  final String stopHint;
  final String? errorMessage;
  final VoidCallback? onMicrophoneTap;
  final VoidCallback? onDoubleTap;
  final List<double> waveformHeights;

  const SpeechSessionControlPanel({
    super.key,
    required this.speakerLabel,
    this.statusLabel,
    this.isListening = true,
    this.pauseHint = 'Tap to Pause',
    this.stopHint = 'Double tap to stop session',
    this.errorMessage,
    this.onMicrophoneTap,
    this.onDoubleTap,
    this.waveformHeights = const [8, 16, 20, 12, 16, 8],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9E8F0)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isListening ? AppColors.darkBlue : AppColors.darkGrey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusLabel ??
                      '${isListening ? 'LISTENING' : 'PAUSED'} • ${speakerLabel.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.blackInterSemiBoldDarkBlue12.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.45,
                  ),
                ),
              ),
              SpeechSessionWaveform(
                barHeights: waveformHeights,
                barWidth: 4,
                spacing: 6,
                color: AppColors.darkBlue,
              ),
            ],
          ),
          const SizedBox(height: 9),
          GestureDetector(
            onTap: onMicrophoneTap,
            onDoubleTap: onDoubleTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.darkBlue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkBlue.withValues(alpha: 0.24),
                        blurRadius: 10,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pauseHint,
                  style: AppStyles.blackInterSemiBoldDarkBlue12.copyWith(
                    fontSize: 10,
                  ),
                ),
                Text(
                  stopHint,
                  style: AppStyles.blackInterSemiBoldDarkBlue12.copyWith(
                    fontSize: 10,
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 300,
                    child: Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.blackInterRegularDarkGrey12.copyWith(
                        fontSize: 10,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
