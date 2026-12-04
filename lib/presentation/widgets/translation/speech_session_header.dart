import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/app_bar_widgets/wordly_logo.dart';
import 'package:depi_final_project/presentation/widgets/profile_widgets/profile_avatar.dart';
import 'package:flutter/material.dart';

/// Header shown at the top of the active speech session.
class SpeechSessionHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;

  const SpeechSessionHeader({super.key, this.onBack, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                onPressed: onBack ?? () => Navigator.maybePop(context),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.black,
                  size: 24,
                ),
                tooltip: 'Back',
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const WordlyLogoWidget(),
                  const SizedBox(width: 8),
                  Text(
                    'Wordly',
                    style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                      fontSize: 18,
                      letterSpacing: -0.35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                onPressed: onProfileTap,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                tooltip: 'Profile',
                icon: const ProfileAvatar(radius: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
