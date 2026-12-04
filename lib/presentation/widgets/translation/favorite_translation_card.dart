import 'package:depi_final_project/features/translation/domain/entities/favorite_translation.dart';
import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../presentation/utils/app_colors.dart';
import '../../../../presentation/utils/app_styles.dart';


/// One saved translation: language pair, time, both texts, and quick actions.
class FavoriteTranslationCard extends StatelessWidget {
  final FavoriteTranslation favorite;
  final bool isSpeaking;
  final VoidCallback onListen;
  final VoidCallback onCopy;
  final VoidCallback onRemove;

  const FavoriteTranslationCard({
    super.key,
    required this.favorite,
    required this.isSpeaking,
    required this.onListen,
    required this.onCopy,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final source = TranslationLanguage.fromCode(favorite.sourceCode);
    final target = TranslationLanguage.fromCode(favorite.targetCode);
    final sourceRtl = source?.isRtl ?? false;
    final targetRtl = target?.isRtl ?? false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBlue.withValues(alpha: .06),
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
              Flexible(
                child: _LanguagePairBadge(
                  sourceName: source?.name ?? favorite.sourceCode,
                  targetName:
                      target?.nativeName ?? target?.name ?? favorite.targetCode,
                  targetIsRtl: targetRtl,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatSavedTime(favorite.savedAt),
                style: AppStyles.blackInterRegularDarkGrey13,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            favorite.sourceText,
            textDirection: sourceRtl ? TextDirection.rtl : TextDirection.ltr,
            textAlign: sourceRtl ? TextAlign.right : TextAlign.left,
            style: AppStyles.blackInterRegularBlack14.copyWith(
              color: AppColors.gray,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.paleLavender,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              favorite.translatedText,
              textDirection: targetRtl ? TextDirection.rtl : TextDirection.ltr,
              textAlign: targetRtl ? TextAlign.right : TextAlign.left,
              style: (targetRtl
                      ? GoogleFonts.notoNaskhArabic()
                      : AppStyles.blackInterRegularBlack14)
                  .copyWith(
                    color: AppColors.black,
                    fontSize: targetRtl ? 17 : 15,
                    height: targetRtl ? 2 : 1.6,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: isSpeaking ? 'Stop' : 'Listen',
                onPressed: onListen,
                icon: Icon(
                  isSpeaking ? Icons.stop_rounded : Icons.volume_up_outlined,
                  size: 20,
                  color: AppColors.darkGrey,
                ),
              ),
              IconButton(
                tooltip: 'Copy translation',
                onPressed: onCopy,
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 19,
                  color: AppColors.darkGrey,
                ),
              ),
              IconButton(
                tooltip: 'Remove favorite',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.star_rounded,
                  size: 24,
                  color: AppColors.darkBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Time for today's items; "3 Dec, 10:45 AM" for older ones.
  static String formatSavedTime(DateTime savedAt, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final hour12 = savedAt.hour % 12 == 0 ? 12 : savedAt.hour % 12;
    final minute = savedAt.minute.toString().padLeft(2, '0');
    final period = savedAt.hour < 12 ? 'AM' : 'PM';
    final time = '$hour12:$minute $period';
    final isToday =
        savedAt.year == current.year &&
        savedAt.month == current.month &&
        savedAt.day == current.day;
    if (isToday) return time;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${savedAt.day} ${months[savedAt.month - 1]}, $time';
  }
}

/// Pill showing "English (US) → العربية".
class _LanguagePairBadge extends StatelessWidget {
  final String sourceName;
  final String targetName;
  final bool targetIsRtl;

  const _LanguagePairBadge({
    required this.sourceName,
    required this.targetName,
    required this.targetIsRtl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lavenderBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              sourceName,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.blackInterSemiBoldDarkBlue12,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 13,
              color: AppColors.darkBlue,
            ),
          ),
          Flexible(
            child: Text(
              targetName,
              overflow: TextOverflow.ellipsis,
              textDirection: targetIsRtl ? TextDirection.rtl : TextDirection.ltr,
              style: (targetIsRtl
                      ? GoogleFonts.notoNaskhArabic()
                      : AppStyles.blackInterSemiBoldDarkBlue12)
                  .copyWith(fontSize: 12, color: AppColors.darkBlue),
            ),
          ),
        ],
      ),
    );
  }
}
