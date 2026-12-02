import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:flutter/material.dart';

/// White rounded card that wraps the form fields of an authentication
/// screen (login, forgot password, and later sign up).
class AuthCard extends StatelessWidget {
  /// Content of the card (usually a Form).
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
