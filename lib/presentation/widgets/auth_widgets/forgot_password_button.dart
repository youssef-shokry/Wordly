import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// Small blue "Forgot Password?" link, aligned to the right under the
/// password field.
class ForgotPasswordButton extends StatelessWidget {
  /// Called when the link is tapped (open the Forgot Password screen).
  final VoidCallback? onPressed;

  const ForgotPasswordButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          'Forgot Password?',
          style: AppStyles.blackInterSemiBoldDarkBlue12,
        ),
      ),
    );
  }
}
