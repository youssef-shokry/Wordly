import 'package:flutter/material.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final Color? fillColor;
  final int? maxLength;
  final bool expands;
  final TextAlignVertical? textAlignVertical;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.controller,
    this.onChanged,
    this.fillColor,
    this.maxLength,
    this.expands = false,
    this.textAlignVertical,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      maxLines: expands ? null : 1,
      expands: expands,
      textAlignVertical: textAlignVertical,
      onChanged: onChanged,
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
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: AppColors.darkGreen)
            : null,
        fillColor: fillColor ?? AppColors.paleLavender,
        filled: true,
        hintText: hintText,
        counterText: maxLength == null ? null : '',
      ),
    );
  }
}
