import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:depi_final_project/presentation/widgets/custom_widgets/custom_text_filed.dart';
import 'package:flutter/material.dart';

/// "Full Name" label + text field with a person icon.
/// Validates the name with [AuthValidators.fullName].
class NameInputField extends StatelessWidget {
  /// Holds the text the user typed, so the parent can read it on submit.
  final TextEditingController controller;

  const NameInputField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Full Name', style: AppStyles.blackInterSemiBoldBlack12),
        const SizedBox(height: 8),
        CustomTextField(
          controller: controller,
          hintText: 'Full Name',
          prefixIcon: Icons.person_outline,
          keyboardType: TextInputType.name,
          // The "next" key on the keyboard jumps to the email field.
          textInputAction: TextInputAction.next,
          // Lets the phone suggest the user's name.
          autofillHints: const [AutofillHints.name],
          validator: AuthValidators.fullName,
        ),
      ],
    );
  }
}
