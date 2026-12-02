import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../presentation/utils/app_colors.dart';
import '../../../../presentation/utils/app_styles.dart';

/// Displays translated text with optional speech and favorite actions.
class TranslationResultCard extends StatelessWidget {
  final String targetLanguage;
  final String translatedText;
  final String? targetNativeName;
  final String? languageBanner;
  final String? transliterationText;
  final bool isRtl;
  final bool isFavorite;
  final bool isSpeaking;
  final VoidCallback? onListen;
  final ValueChanged<bool>? onFavoriteChanged;

  const TranslationResultCard({
    super.key,
    required this.targetLanguage,
    required this.translatedText,
    this.targetNativeName,
    this.languageBanner,
    this.transliterationText,
    this.isRtl = false,
    this.isFavorite = false,
    this.isSpeaking = false,
    this.onListen,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.electricBlue, width: 1.5),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBlue.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 5,
                  children: [
                    Text(
                      targetLanguage,
                      style: AppStyles.blackInterSemiBoldDarkBlue14,
                    ),
                    if (targetNativeName != null)
                      Text(
                        '($targetNativeName)',
                        textDirection: isRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: AppStyles.blackInterSemiBoldDarkBlue14.copyWith(
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (languageBanner != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paleLavender,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    languageBanner!,
                    style: AppStyles.blackInterRegularDarkGrey12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            translatedText,
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            textAlign: isRtl ? TextAlign.right : TextAlign.left,
            style: AppStyles.blackInterSemiBoldBlack20.copyWith(
              fontSize: 18,
              height: 1.65,
              letterSpacing: isRtl ? 0 : -0.2,
            ),
          ),
          if (transliterationText != null &&
              transliterationText!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              transliterationText!,
              style: AppStyles.blackInterRegularDarkGrey14.copyWith(
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.paleLavender),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: onListen,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.darkBlue,
                  backgroundColor: AppColors.paleBlue.withValues(alpha: .55),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                icon: Icon(
                  isSpeaking ? Icons.stop_rounded : Icons.volume_up_outlined,
                  size: 17,
                  color: AppColors.darkBlue,
                ),
                label: Text(
                  isSpeaking ? 'Stop' : 'Listen',
                  style: AppStyles.blackInterSemiBoldDarkBlue12,
                ),
              ),
              const Spacer(),
              if (onFavoriteChanged != null)
                IconButton(
                  tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                  onPressed: () => onFavoriteChanged!(!isFavorite),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 20,
                    color: AppColors.darkBlue,
                  ),
                ),
              IconButton(
                tooltip: 'Copy translation',
                visualDensity: VisualDensity.compact,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: translatedText));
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
        ],
      ),
    );
  }
}
