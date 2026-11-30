import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_button.dart';
import 'package:flutter/material.dart';

/// Full-width blue button that sends the password reset email.
/// Pinned to the bottom of the Forgot Password screen.
class SendResetEmailButton extends StatelessWidget {
  /// Called when the button is tapped.
  final VoidCallback? onPressed;

  const SendResetEmailButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      textButton: 'Send The Rest Email',
      font: AppStyles.blackInterSemiBoldWhite14,
      // Same blue as the login button.
      backGroundColor: const Color(0xff2563EB),
      onPressed: onPressed,
    );
  }
}
