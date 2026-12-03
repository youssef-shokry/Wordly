import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// Displays offline readiness while the session prepares its local services.
class SpeechSessionSetupCard extends StatelessWidget {
  final String message;
  final String? errorMessage;

  const SpeechSessionSetupCard({
    super.key,
    required this.message,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorMessage != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          if (!hasError)
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.electricBlue,
              ),
            )
          else
            const Icon(
              Icons.info_outline_rounded,
              size: 28,
              color: AppColors.electricBlue,
            ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppStyles.blackInterSemiBoldBlack14,
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: AppStyles.blackInterRegularDarkGrey12,
            ),
          ],
        ],
      ),
    );
  }
}
