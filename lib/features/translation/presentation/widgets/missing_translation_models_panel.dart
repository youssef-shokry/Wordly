import 'package:flutter/material.dart';

import '../../../../presentation/utils/app_colors.dart';
import '../../../../presentation/utils/app_styles.dart';
import '../../domain/entities/translation_language.dart';

/// Explains which models are missing and offers an action to download them.
class MissingTranslationModelsPanel extends StatelessWidget {
  final List<TranslationLanguage> languages;
  final bool isDownloading;
  final VoidCallback onDownload;

  const MissingTranslationModelsPanel({
    super.key,
    required this.languages,
    required this.isDownloading,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.paleBlue),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Language models required',
          style: AppStyles.blackInterSemiBoldDarkBlue14,
        ),
        const SizedBox(height: 4),
        Text(
          'Download ${languages.map((language) => language.name).join(' and ')} to translate offline. Internet is needed for the first download.',
          style: AppStyles.blackInterRegularDarkGrey12,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: isDownloading ? null : onDownload,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkBlue,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isDownloading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : const Text('Download language models'),
          ),
        ),
      ],
    ),
  );
}
