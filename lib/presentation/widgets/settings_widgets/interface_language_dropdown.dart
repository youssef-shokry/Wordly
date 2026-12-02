import 'package:depi_final_project/models/interface_language.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/settings_widgets/interface_language_option.dart';
import 'package:flutter/material.dart';

/// Dropdown that lets the user pick an interface language.
/// The three selectors on the settings screen (source, target, interface)
/// are all instances of this widget.
class InterfaceLanguageDropdown extends StatelessWidget {
  final InterfaceLanguage language;
  final List<InterfaceLanguage> languages;
  final ValueChanged<InterfaceLanguage> onChanged;
  final String? label;
  final bool showBadge;
  final bool highlighted;

  const InterfaceLanguageDropdown({
    super.key,
    required this.language,
    required this.languages,
    required this.onChanged,
    this.label,
    this.showBadge = true,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    // Match by code so the value is always one of the items in the list.
    final selected = languages.firstWhere(
      (l) => l.code == language.code,
      orElse: () => languages.first,
    );

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.paleLavender,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<InterfaceLanguage>(
          value: selected,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.white,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.darkGrey,
          ),
          selectedItemBuilder: (_) => languages
              .map(
                (l) => InterfaceLanguageOption(
                  language: l,
                  label: label,
                  showBadge: showBadge,
                  highlighted: highlighted,
                ),
              )
              .toList(),
          items: languages
              .map(
                (l) => DropdownMenuItem<InterfaceLanguage>(
                  value: l,
                  child: InterfaceLanguageOption(
                    language: l,
                    showBadge: showBadge,
                    highlighted: highlighted && l.code == selected.code,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}
