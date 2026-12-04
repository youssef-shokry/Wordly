import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

import 'speech_session_waveform.dart';

/// Live, in-progress transcript shown at the end of the conversation timeline.
class SpeechSessionLiveTranscriptCard extends StatelessWidget {
  final String speakerLabel;
  final String transcript;
  final String statusLabel;
  final List<double> waveformHeights;

  const SpeechSessionLiveTranscriptCard({
    super.key,
    required this.speakerLabel,
    required this.transcript,
    this.statusLabel = 'Live Ingestion',
    this.waveformHeights = const [8, 16, 20, 12, 16, 8],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lavenderBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.electricBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  speakerLabel.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.blackInterSemiBoldDarkBlue12.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.55,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.darkBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusLabel,
                      style: AppStyles.blackInterSemiBoldDarkBlue10.copyWith(
                        fontSize: 9,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            transcript,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.blackInterItalicBlack16.copyWith(
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 6),
          SpeechSessionWaveform(
            barHeights: waveformHeights,
            color: AppColors.darkBlue,
            spacing: 4,
          ),
        ],
      ),
    );
  }
}
