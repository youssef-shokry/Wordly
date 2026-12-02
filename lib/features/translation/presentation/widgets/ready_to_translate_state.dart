import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../presentation/utils/app_assets.dart';
import '../../../../presentation/utils/app_colors.dart';
import '../../../../presentation/utils/app_styles.dart';

/// Shows guidance while no translation result is available yet.
class ReadyToTranslateState extends StatelessWidget {
  const ReadyToTranslateState({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.paleBlue,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    AppAssets.langIcon,
                    width: 28,
                    height: 28,
                    semanticsLabel: 'Text translation',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Ready to explore',
                style: AppStyles.blackInterSemiBoldBlack20.copyWith(
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your translation will appear here once you enter text above.',
                textAlign: TextAlign.center,
                style: AppStyles.blackInterRegularDarkGrey12.copyWith(
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
