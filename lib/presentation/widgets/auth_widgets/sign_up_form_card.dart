import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/auth_card.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/email_input_field.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/name_input_field.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/password_input_field.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/password_requirements.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/sign_up_button.dart';
import 'package:flutter/material.dart';

/// White rounded card that holds the sign up form:
/// name, email and password fields, the password checklist and the
/// "Sign Up" button (the button lives inside the card in this design).
///
/// It does not own any state. The screen creates the [formKey] and the
/// controllers, so it can validate the form and read the values.
class SignUpFormCard extends StatelessWidget {
  /// Key used by the screen to call `validate()` on the whole form.
  final GlobalKey<FormState> formKey;

  /// Controller of the full name field.
  final TextEditingController nameController;

  /// Controller of the email field.
  final TextEditingController emailController;

  /// Controller of the password field (also drives the checklist).
  final TextEditingController passwordController;

  /// Called when the "Sign Up" button is tapped, or when the user presses
  /// "done" on the password keyboard.
  final VoidCallback? onSubmit;

  const SignUpFormCard({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return AuthCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NameInputField(controller: nameController),
            const SizedBox(height: 16),
            EmailInputField(controller: emailController, hintText: 'Email'),
            const SizedBox(height: 16),
            PasswordInputField(
              controller: passwordController,
              hintText: 'password',
              // Stricter rule than login: 8+ characters, number and symbol.
              validator: AuthValidators.newPassword,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => onSubmit?.call(),
            ),
            const SizedBox(height: 12),
            PasswordRequirements(controller: passwordController),
            const SizedBox(height: 32),
            SignUpButton(onPressed: onSubmit),
          ],
        ),
      ),
    );
  }
}
