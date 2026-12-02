import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;

  /// Optional icon shown at the start of the field.
  final IconData? prefixIcon;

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

  final ValueChanged<String>? onChanged;

  final int? maxLength;

  /// Makes the field fill its parent's height. Not for password fields.
  final bool expands;

  final Color? fillColor;

  final TextAlignVertical? textAlignVertical;

  /// Returns an error message, or null when the value is valid.
  /// Only runs when the field is inside a Form that calls validate().
  final String? Function(String?)? validator;

  /// Called when the user presses the keyboard action key.
  final ValueChanged<String>? onFieldSubmitted;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.suffix,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.maxLength,
    this.expands = false,
    this.fillColor,
    this.textAlignVertical,
    this.validator,
    this.onFieldSubmitted,
  }) : assert(
  !(obscureText && expands),
  'A password field cannot expand.',
  );

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    );
    final errorBorder = border.copyWith(
      borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
    );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      maxLength: maxLength,
      expands: expands,
      maxLines: expands ? null : 1,
      textAlignVertical: textAlignVertical,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        // suffix wins, then suffixIcon, otherwise nothing is shown.
        suffixIcon: suffix ??
            (suffixIcon != null
                ? Icon(suffixIcon, color: AppColors.darkGreen)
                : null),
        filled: true,
        fillColor: fillColor ?? AppColors.paleLavender,
        hintText: hintText,
        // Hides the character counter when a limit is set.
        counterText: maxLength == null ? null : '',
      ),
    );
  }
}