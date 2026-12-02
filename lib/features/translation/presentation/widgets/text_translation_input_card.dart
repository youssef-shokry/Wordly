import 'package:flutter/material.dart';

import '../../../../presentation/utils/app_colors.dart';
import '../../../../presentation/utils/app_styles.dart';
import '../../../../presentation/widgets/custom_widgets/custom_text_filed.dart';

/// Displays the source text editor and its paste, clear, listen, and translate actions.
class TextTranslationInputCard extends StatelessWidget {
  final TextEditingController controller;
  final String sourceName;
  final int maxCharacters;
  final VoidCallback onPaste;
  final VoidCallback onClear;
  final VoidCallback onTranslate;
  final ValueChanged<String> onChanged;
  final VoidCallback? onListenSource;
  final bool isSpeaking;
  final bool isBusy;

  const TextTranslationInputCard({
    super.key,
    required this.controller,
    required this.sourceName,
    required this.maxCharacters,
    required this.onPaste,
    required this.onClear,
    required this.onTranslate,
    required this.onChanged,
    this.onListenSource,
    this.isSpeaking = false,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return Container(
      height: 218,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.paleLavender),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: .035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sourceName.toUpperCase(),
                  style: AppStyles.blackInterSemiBoldElectricBlue10.copyWith(
                    letterSpacing: .7,
                  ),
                ),
              ),
              if (controller.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear text',
                  onPressed: onClear,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.darkGrey,
                  ),
                ),
            ],
          ),
          Expanded(
            child: CustomTextField(
              hintText: 'Enter text, paste, or speak...',
              controller: controller,
              maxLength: maxCharacters,
              fillColor: AppColors.white,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: onChanged,
            ),
          ),
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.paleLavender),
          const SizedBox(height: 6),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: onPaste,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.darkGrey,
                  backgroundColor: AppColors.lightBg,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(
                  Icons.content_paste_rounded,
                  size: 14,
                  color: AppColors.darkGrey,
                ),
                label: Text(
                  'Paste',
                  style: AppStyles.blackInterSemiBoldDarkGrey12,
                ),
              ),
              IconButton(
                tooltip: isSpeaking ? 'Stop speaking' : 'Listen to source text',
                onPressed: hasText ? onListenSource : null,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isSpeaking ? Icons.stop_rounded : Icons.volume_up_outlined,
                  size: 17,
                  color: AppColors.darkGrey,
                ),
              ),
              const Spacer(),
              Text(
                '${controller.text.length} / $maxCharacters',
                style: AppStyles.blackInterRegularDarkGrey12,
              ),
              const SizedBox(width: 10),
              Material(
                color: hasText ? AppColors.darkBlue : AppColors.paleBlue,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: hasText && !isBusy ? onTranslate : null,
                  child: SizedBox.square(
                    dimension: 36,
                    child: isBusy
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: hasText
                                ? AppColors.white
                                : AppColors.electricBlue,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
