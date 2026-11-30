import 'package:depi_final_project/presentation/utils/app_assets.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Top part of every authentication screen: the big Wordly logo with an
/// optional title underneath (e.g. "Welcome back").
class AuthHeader extends StatelessWidget {
  /// Heading shown under the logo. When null, only the logo is shown
  /// (Forgot Password screen).
  final String? title;

  const AuthHeader({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dedicated large logo (181x133, the size used in the design),
        // so it is drawn at its own size and does not need to be scaled.
        SvgPicture.asset(AppAssets.logoIcon),
        if (title != null) ...[
          const SizedBox(height: 12),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: AppStyles.blackJakartaBoldBlack32,
          ),
        ],
      ],
    );
  }
}
