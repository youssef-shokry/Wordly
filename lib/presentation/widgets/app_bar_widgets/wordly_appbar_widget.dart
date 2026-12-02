import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/screens/edit_profile_screen.dart';

import 'package:flutter/material.dart';

import 'wordly_logo.dart';
import '../profile_widgets/profile_avatar.dart';

class WordlyAppbarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  /// Hide the profile avatar (used by the Edit Profile screen itself).
  final bool showProfile;

  const WordlyAppbarWidget({super.key, this.showProfile = true});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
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
        if (showProfile)
          InkWell(
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EditProfileScreen()),
            );
          },
          child: const ProfileAvatar(radius: 18),
        ),
      ],
    );
  }
}
