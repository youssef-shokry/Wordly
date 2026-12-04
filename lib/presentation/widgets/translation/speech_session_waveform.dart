import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// Compact waveform preview used by the session status and audio badges.
class SpeechSessionWaveform extends StatelessWidget {
  final List<double> barHeights;
  final Color color;
  final double barWidth;
  final double spacing;

  const SpeechSessionWaveform({
    super.key,
    this.barHeights = const [8, 16, 20, 12, 16, 8],
    this.color = AppColors.darkBlue,
    this.barWidth = 4,
    this.spacing = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: barHeights.isEmpty
          ? 0
          : barHeights.reduce((a, b) => a > b ? a : b),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var index = 0; index < barHeights.length; index++) ...[
            if (index > 0) SizedBox(width: spacing),
            Container(
              width: barWidth,
              height: barHeights[index],
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(barWidth),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
