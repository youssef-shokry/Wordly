import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_text_filed.dart';
import 'package:flutter/material.dart';

/// "Email" label + text field with an envelope icon.
/// Validates the address with [AuthValidators.email].
class EmailInputField extends StatelessWidget {
  /// Holds the text the user typed, so the parent can read it on submit.
  final TextEditingController controller;

  /// Placeholder text shown while the field is empty.
  final String hintText;

  /// What the keyboard action key does. "next" jumps to the next field
  /// (login), "done" finishes the form (forgot password).
  final TextInputAction textInputAction;

  /// Called when the user presses the keyboard action key.
  final ValueChanged<String>? onSubmitted;

  const EmailInputField({
    super.key,
    required this.controller,
    this.hintText = 'name@work-email.com',
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Email', style: AppStyles.blackInterSemiBoldBlack12),
        const SizedBox(height: 8),
        CustomTextField(
          controller: controller,
          hintText: hintText,
          prefixIcon: Icons.mail_outline,
          // Shows the email keyboard (with the @ key) on mobile.
          keyboardType: TextInputType.emailAddress,
          textInputAction: textInputAction,
          onFieldSubmitted: onSubmitted,
          // Lets the phone suggest saved emails.
          autofillHints: const [AutofillHints.email],
          validator: AuthValidators.email,
        ),
      ],
    );
  }
}
