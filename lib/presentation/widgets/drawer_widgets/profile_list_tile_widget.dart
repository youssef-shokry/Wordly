import 'package:flutter/material.dart';
import '../../utils/app_styles.dart';
import '../profile_widgets/profile_avatar.dart';

class ProfileListTile extends StatelessWidget {
  final String name;
  final String jobTitle;

  const ProfileListTile({
    super.key,
    required this.name,
    required this.jobTitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const ProfileAvatar(radius: 24),
      title: Text(
        name,
        style: AppStyles.blackInterSemiBoldBlack14,
      ),
      subtitle: Text(
        jobTitle,
        style: AppStyles.whiteInterRegularDarkGrey12,
      ),
    );
  }
}