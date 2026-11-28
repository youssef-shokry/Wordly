import 'package:depi_final_project/models/language.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/translation_widgets/speaker_language_card_content.dart';
import 'package:flutter/material.dart';

/// Rounded, selectable language card for one speaker.
class SpeakerLanguageCard extends StatelessWidget {
  final String speakerLabel;
  final Language language;
  final List<Language> languages;
  final ValueChanged<Language> onChanged;
  final bool highlighted;
  final bool compact;
  final Offset slideFrom;
  final Color backgroundColor;

  const SpeakerLanguageCard({
    super.key,
    required this.speakerLabel,
    required this.language,
    required this.languages,
    required this.onChanged,
    required this.compact,
    required this.slideFrom,
    this.highlighted = false,
    this.backgroundColor = AppColors.wight,
  });

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = languages.firstWhere(
      (item) => item.code == language.code,
      orElse: () => language,
    );

    return SizedBox(
      height: 100,
      width: double.infinity,
      child: PopupMenuButton<Language>(
        tooltip: 'Select $speakerLabel language',
        position: PopupMenuPosition.under,
        borderRadius: BorderRadius.circular(20),
        color: AppColors.wight,
        onSelected: onChanged,
        itemBuilder: (context) => languages
            .map(
              (item) => PopupMenuItem<Language>(
                value: item,
                child: Text(
                  item.nativeName ?? item.name,
                  textDirection: item.code == 'AR'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: AppStyles.blackInterSemiBoldBlack14,
                ),
              ),
            )
            .toList(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 16),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final curvedAnimation = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOutCubic,
                );

                return FadeTransition(
                  opacity: curvedAnimation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: slideFrom,
                      end: Offset.zero,
                    ).animate(curvedAnimation),
                    child: child,
                  ),
                );
              },
              child: SpeakerLanguageCardContent(
                key: ValueKey(selectedLanguage.code),
                speakerLabel: speakerLabel,
                language: selectedLanguage,
                highlighted: highlighted,
                compact: compact,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
