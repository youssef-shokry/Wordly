import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// "Already have an account? Log In" line shown under the sign up card.
class LogInPrompt extends StatelessWidget {
  /// Called when "Log In" is tapped (go back to the Login screen).
  final VoidCallback? onLogInPressed;

  const LogInPrompt({super.key, this.onLogInPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: AppStyles.blackInterRegularDarkGrey14.copyWith(
            color: AppColors.gray,
          ),
        ),
        TextButton(
          onPressed: onLogInPressed,
          child: Text('Log In', style: AppStyles.blackInterSemiBoldDarkBlue14),
        ),
      ],
    );
  }
}
