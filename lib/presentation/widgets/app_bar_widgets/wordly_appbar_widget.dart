import 'package:depi_final_project/presentation/utils/app_assets.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';

import 'package:flutter/material.dart';

import 'wordly_logo.dart';
import '../mockup_img_widget.dart';

class WordlyAppbarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const WordlyAppbarWidget({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.wight,
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WordlyLogoWidget(),
          SizedBox(width: 10),
          Text('Wordly', style: AppStyles.blackJakartaSemiBoldBlack18),
        ],
      ),
      actionsPadding: EdgeInsets.only(right: 16),
      actions: [
        MockupImgWidget(assetPath: AppAssets.profile, padding: 6,)
      ],
    );
  }
}
