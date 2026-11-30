import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

/// Dark bar shown at the bottom of the login screen after the reset email
/// was sent: "Reset Email Sent Please Check Your Email Inbox".
class ResetEmailSentSnackBar extends SnackBar {
  ResetEmailSentSnackBar({super.key})
    : super(
        content: Text(
          'Reset Email Sent Please Check Your Email Inbox',
          style: AppStyles.blackJakartaSemiBoldWhite15,
        ),
        duration: const Duration(seconds: 4),
      );

  /// Shows the snack bar on the nearest Scaffold, replacing any snack bar
  /// that is still visible.
  static void show(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(ResetEmailSentSnackBar());
  }
}
