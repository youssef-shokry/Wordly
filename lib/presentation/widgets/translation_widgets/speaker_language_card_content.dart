import 'package:depi_final_project/models/language.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/settings_widgets/language_badge.dart';
import 'package:flutter/material.dart';

/// Visual contents shared by speaker language cards.
class SpeakerLanguageCardContent extends StatelessWidget {
  final String speakerLabel;
  final Language language;
  final bool highlighted;
  final bool compact;

  const SpeakerLanguageCardContent({
    super.key,
    required this.speakerLabel,
    required this.language,
    required this.highlighted,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompactContents();

    return Row(
      children: [
        LanguageBadge(
          code: language.code,
          highlighted: highlighted,
          size: 42,
          fontSize: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: highlighted ? AppColors.lightBlue : AppColors.paleBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  speakerLabel,
                  maxLines: 1,
                  style: AppStyles.blackInterSemiBoldBlack14.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.25,
                    color: highlighted
                        ? AppColors.darkBlue
                        : AppColors.lightBlue,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  language.nativeName ?? language.name,
                  maxLines: 1,
                  textDirection: language.code == 'AR'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.darkGrey,
          size: 26,
        ),
      ],
    );
  }

  Widget _buildCompactContents() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _speakerLabel(fontSize: 12, horizontalPadding: 9),
        const SizedBox(height: 8),
        Row(
          children: [
            LanguageBadge(
              code: language.code,
              highlighted: highlighted,
              size: 30,
              fontSize: 11,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                language.nativeName ?? language.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textDirection: language.code == 'AR'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.15,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.darkGrey,
              size: 20,
            ),
          ],
        ),
      ],
    );
  }

  Widget _speakerLabel({
    required double fontSize,
    required double horizontalPadding,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.lightBlue : AppColors.paleBlue,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        speakerLabel,
        maxLines: 1,
        style: AppStyles.blackInterSemiBoldBlack14.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: highlighted ? AppColors.darkBlue : AppColors.lightBlue,
        ),
      ),
    );
  }
}
