import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/email_input_field.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/forgot_password_button.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/password_input_field.dart';
import 'package:flutter/material.dart';

/// White rounded card that holds the login form:
/// email field, password field and the "Forgot Password?" link.
///
/// It does not own any state. The screen creates the [formKey] and the
/// controllers, so it can validate the form and read the values.
class LoginFormCard extends StatelessWidget {
  /// Key used by the screen to call `validate()` on the whole form.
  final GlobalKey<FormState> formKey;

  /// Controller of the email field.
  final TextEditingController emailController;

  /// Controller of the password field.
  final TextEditingController passwordController;

  /// Called when "Forgot Password?" is tapped.
  final VoidCallback? onForgotPasswordPressed;

  /// Called when the user presses "done" on the password keyboard.
  final VoidCallback? onSubmit;

  const LoginFormCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    this.onForgotPasswordPressed,
    this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmailInputField(controller: emailController),
            const SizedBox(height: 16),
            PasswordInputField(
              controller: passwordController,
              onSubmitted: (_) => onSubmit?.call(),
            ),
            ForgotPasswordButton(onPressed: onForgotPasswordPressed),
          ],
        ),
      ),
    );
  }
}
