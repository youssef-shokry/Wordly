import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_styles.dart';

/// Shows the translated text or a short empty-state hint.
class TranslationResultCard extends StatelessWidget {
  final String? translatedText;

  const TranslationResultCard({super.key, this.translatedText});

  @override
  Widget build(BuildContext context) {
    final hasTranslation = translatedText?.isNotEmpty == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TRANSLATION', style: AppStyles.blackInterSemiBoldDarkGrey14),
              if (hasTranslation)
                IconButton(
                  tooltip: 'Copy translation',
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: translatedText!),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.darkGrey,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hasTranslation ? translatedText! : 'Your translation will appear here.',
            style: hasTranslation
                ? AppStyles.blackInterRegularBlack16
                : AppStyles.blackInterRegularCoolGray16,
          ),
        ],
      ),
    );
  }
}
