import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// "Don't have an account? Sign Up" line shown under the login button.
class SignUpPrompt extends StatelessWidget {
  /// Called when "Sign Up" is tapped (open the Sign Up screen).
  final VoidCallback? onSignUpPressed;

  const SignUpPrompt({super.key, this.onSignUpPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: AppStyles.blackInterRegularDarkGrey14.copyWith(
            color: AppColors.gray,
          ),
        ),
        TextButton(
          onPressed: onSignUpPressed,
          child: Text('Sign Up', style: AppStyles.blackInterSemiBoldDarkBlue14),
        ),
      ],
    );
  }
}
