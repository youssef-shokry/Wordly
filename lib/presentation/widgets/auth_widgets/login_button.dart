import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_button.dart';
import 'package:flutter/material.dart';

/// Full-width blue button that submits the login form.
class LoginButton extends StatelessWidget {
  /// Called when the button is tapped.
  final VoidCallback? onPressed;

  const LoginButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      textButton: 'Login In',
      font: AppStyles.blackInterSemiBoldWhite14,
      // Same blue used by the "Save Changes" button in Edit Profile.
      backGroundColor: const Color(0xff2563EB),
      onPressed: onPressed,
    );
  }
}
