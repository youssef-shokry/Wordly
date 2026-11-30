import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_text_filed.dart';
import 'package:flutter/material.dart';

/// "Password" label + text field with a lock icon and an eye button that
/// shows / hides the typed password.
/// Validates the value with [AuthValidators.password].
class PasswordInputField extends StatefulWidget {
  /// Holds the text the user typed, so the parent can read it on submit.
  final TextEditingController controller;

  /// Called when the user presses "done" on the keyboard
  /// (the login screen uses it to submit the form).
  final ValueChanged<String>? onSubmitted;

  const PasswordInputField({
    super.key,
    required this.controller,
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
        Text('Password', style: AppStyles.blackInterSemiBoldBlack12),
        const SizedBox(height: 8),
        CustomTextField(
          controller: widget.controller,
          hintText: 'Enter your password',
          prefixIcon: Icons.lock_outline,
          obscureText: _isPasswordHidden,
          // The "done" key on the keyboard finishes the form.
          textInputAction: TextInputAction.done,
          // Lets the phone suggest saved passwords.
          autofillHints: const [AutofillHints.password],
          validator: AuthValidators.password,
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
