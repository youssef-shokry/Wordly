import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_text_filed.dart';
import 'package:flutter/material.dart';

/// "Password" label + text field with a lock icon and an eye button that
/// shows / hides the typed password.
///
/// Used by login (default settings) and by sign up, which passes its own
/// [hintText], [validator] and [autofillHints].
class PasswordInputField extends StatefulWidget {
  /// Holds the text the user typed, so the parent can read it on submit.
  final TextEditingController controller;

  /// Placeholder text shown while the field is empty.
  final String hintText;

  /// Text shown above the field.
  final String label;

  /// Returns an error message, or null when the value is valid.
  /// Defaults to the login rule ([AuthValidators.password]); sign up uses
  /// [AuthValidators.newPassword].
  final String? Function(String?)? validator;

  /// What the phone should autofill here. "password" suggests a saved
  /// password (login), "newPassword" suggests a strong new one (sign up).
  final Iterable<String> autofillHints;

  /// Called when the user presses "done" on the keyboard
  /// (the screens use it to submit the form).
  final ValueChanged<String>? onSubmitted;

  const PasswordInputField({
    super.key,
    required this.controller,
    this.hintText = 'Enter your password',
    this.label = 'Password',
    this.validator = AuthValidators.password,
    this.autofillHints = const [AutofillHints.password],
    this.onSubmitted,
  });

  @override
  State<PasswordInputField> createState() => _PasswordInputFieldState();
}

class _PasswordInputFieldState extends State<PasswordInputField> {
  // true = dots are shown, false = the real password is visible.
  bool _isPasswordHidden = true;

  void _togglePasswordVisibility() {
    setState(() => _isPasswordHidden = !_isPasswordHidden);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppStyles.blackInterSemiBoldBlack12),
        const SizedBox(height: 8),
        CustomTextField(
          controller: widget.controller,
          hintText: widget.hintText,
          prefixIcon: Icons.lock_outline,
          obscureText: _isPasswordHidden,
          // The "done" key on the keyboard finishes the form.
          textInputAction: TextInputAction.done,
          // Lets the phone suggest saved / strong passwords.
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          // Eye button on the right side of the field.
          suffix: IconButton(
            tooltip: _isPasswordHidden ? 'Show password' : 'Hide password',
            onPressed: _togglePasswordVisibility,
            icon: Icon(
              _isPasswordHidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.darkGrey,
            ),
          ),
        ),
      ],
    );
  }
}
