import 'package:depi_final_project/presentation/utils/app_assets.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Circular control that swaps the selected language pair.
class LanguageSwapButton extends StatefulWidget {
  final VoidCallback onPressed;
  final double size;

  const LanguageSwapButton({
    super.key,
    required this.onPressed,
    required this.size,
  });

  @override
  State<LanguageSwapButton> createState() => _LanguageSwapButtonState();
}

class _LanguageSwapButtonState extends State<LanguageSwapButton> {
  double _turns = 0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkBlue,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          setState(() => _turns += 0.5);
          widget.onPressed();
        },
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedRotation(
            turns: _turns,
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeInOutCubic,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: SvgPicture.asset(
                AppAssets.whiteSwitchIcon,
                width: widget.size >= 60 ? 30 : 24,
                semanticsLabel: 'Swap languages',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
