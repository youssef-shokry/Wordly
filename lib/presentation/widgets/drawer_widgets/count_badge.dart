import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';

class CountBadge extends StatefulWidget {
  final int number;
  const CountBadge({super.key, this.number = 0});

  @override
  State<CountBadge> createState() => _CountBadgeState();
}

class _CountBadgeState extends State<CountBadge> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 15,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: AppColors.lavenderBg,
      ),
      child: Text(
        widget.number.toString(),
        style: AppStyles.blackInterSemiBoldBlack12,
        textAlign: TextAlign.center,
      ),
    );
  }
}
