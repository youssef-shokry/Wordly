import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

import 'speech_session_waveform.dart';

/// A source utterance or its synthesized translation in the session timeline.
class SpeechSessionUtteranceCard extends StatelessWidget {
  final String languageLabel;
  final String text;
  final String timeLabel;
  final bool isTranslation;
  final bool isRtl;
  final bool audioSynced;
  final VoidCallback? onReplay;

  const SpeechSessionUtteranceCard({
    super.key,
    required this.languageLabel,
    required this.text,
    this.timeLabel = '10:14 AM',
    this.isTranslation = false,
    this.isRtl = false,
    this.audioSynced = true,
    this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = isTranslation
        ? AppColors.darkBlue
        : AppColors.electricBlue;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: isTranslation ? AppColors.lavenderBg : AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: foreground,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        languageLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.blackInterSemiBoldDarkBlue12.copyWith(
                          color: foreground,
                          fontSize: 10,
                          letterSpacing: 0.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isTranslation)
                _AudioSyncedBadge(onReplay: onReplay)
              else ...[
                Text(
                  timeLabel,
                  style: AppStyles.blackInterRegularDarkGrey12.copyWith(
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 6),
                _ReplayButton(onPressed: onReplay),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            text,
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            textAlign: isRtl ? TextAlign.right : TextAlign.left,
            style: AppStyles.blackInterRegularBlack16.copyWith(
              fontSize: isRtl ? 18 : 16,
              height: isRtl ? 1.6 : 1.5,
              letterSpacing: isRtl ? 0 : -0.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioSyncedBadge extends StatelessWidget {
  final VoidCallback? onReplay;

  const _AudioSyncedBadge({this.onReplay});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE4FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SpeechSessionWaveform(
            barHeights: [7, 11, 8],
            barWidth: 2,
            spacing: 2,
            color: AppColors.darkBlue,
          ),
          const SizedBox(width: 4),
          Text(
            'Audio Synced',
            style: AppStyles.blackInterSemiBoldDarkBlue10.copyWith(
              fontSize: 9,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(width: 3),
          _ReplayButton(onPressed: onReplay, size: 14),
        ],
      ),
    );
  }
}

class _ReplayButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const _ReplayButton({this.onPressed, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        iconSize: size,
        visualDensity: VisualDensity.compact,
        constraints: BoxConstraints.tightFor(width: size, height: size),
        icon: const Icon(Icons.volume_up_rounded, color: AppColors.gray),
        tooltip: 'Replay audio',
      ),
    );
  }
}
