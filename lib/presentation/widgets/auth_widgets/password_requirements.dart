import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/utils/auth_validators.dart';
import 'package:flutter/material.dart';

/// Small checklist under the sign up password field:
/// "8+ characters" and "Number & special symbol".
///
/// It listens to the password [controller], so each check turns blue as
/// soon as the typed password satisfies that rule. The rules themselves
/// live in [AuthValidators], so the checklist and the form validation can
/// never disagree.
class PasswordRequirements extends StatelessWidget {
  /// The same controller used by the password field.
  final TextEditingController controller;

  const PasswordRequirements({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    // Rebuilds only this checklist on every keystroke.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final password = value.text;
        // Wrap moves the second rule to the next line on narrow phones.
        return Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _RequirementItem(
              label: '${AuthValidators.minNewPasswordLength}+ characters',
              isMet: AuthValidators.hasMinNewPasswordLength(password),
            ),
            _RequirementItem(
              label: 'Number & special symbol',
              isMet: AuthValidators.hasNumberAndSymbol(password),
            ),
          ],
        );
      },
    );
  }
}

/// One line of the checklist: a check icon + the rule text.
class _RequirementItem extends StatelessWidget {
  /// Text of the rule.
  final String label;

  /// true = the rule is satisfied (blue check), false = not yet (gray).
  final bool isMet;

  const _RequirementItem({required this.label, required this.isMet});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: isMet ? AppColors.darkBlue : AppColors.coolGray,
        ),
        const SizedBox(width: 6),
        Text(label, style: AppStyles.blackInterSemiBoldBlack10),
      ],
    );
  }
}
