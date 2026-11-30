import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';

/// Rounded lavender text field with a leading icon. Used by Edit Profile
/// and by the login form. Every option except [hintText] and [prefixIcon]
/// is optional, so existing usages keep working.
class CustomTextField extends StatelessWidget {
  /// Gray placeholder text shown while the field is empty.
  final String hintText;

  /// Icon shown at the start of the field.
  final IconData prefixIcon;

  /// Static green icon at the end of the field (e.g. "verified").
  final IconData? suffixIcon;

  /// Interactive trailing widget (e.g. a show/hide password button).
  /// When given, it is used instead of [suffixIcon].
  final Widget? suffix;

  /// Gives the parent access to the typed text.
  final TextEditingController? controller;

  /// Hides the characters (dots) for passwords.
  final bool obscureText;

  /// Keyboard layout to show (email, number, ...).
  final TextInputType? keyboardType;

  /// What the keyboard action key does (next, done, ...).
  final TextInputAction? textInputAction;

  /// Lets the phone autofill saved values (email, password, ...).
  final Iterable<String>? autofillHints;

  /// Returns an error message, or null when the value is valid.
  /// Only runs when the field is inside a Form that calls validate().
  final String? Function(String?)? validator;

  /// Called when the user presses the keyboard action key.
  final ValueChanged<String>? onFieldSubmitted;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.suffix,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: AppColors.paleLavender,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: AppColors.red),
        ),
        prefixIcon: Icon(prefixIcon),
        suffixIcon:
            suffix ??
            (suffixIcon != null
                ? Icon(suffixIcon, color: AppColors.darkGreen)
                : null),
        fillColor: AppColors.paleLavender,
        filled: true,
        hintText: hintText,
      ),
    );
  }
}
