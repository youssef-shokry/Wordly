import 'package:depi_final_project/presentation/utils/app_assets.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({super.key});

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  final List<Tab> tabs = [
    Tab(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Builder(
            builder: (context) => SvgPicture.asset(
              AppAssets.textTabIcon,
              colorFilter: ColorFilter.mode(
                IconTheme.of(context).color!,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text("Text"),
        ],
      ),
    ),
    Tab(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Builder(
            builder: (context) => SvgPicture.asset(
              AppAssets.liveSpeechTabIcon,
              colorFilter: ColorFilter.mode(
                IconTheme.of(context).color!,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text("Live Speech"),
        ],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        color: AppColors.paleLavender,
      ),
      child: TabBar(
        padding: EdgeInsets.all(8),
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        labelColor: AppColors.electricBlue,
        labelStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        indicatorColor: AppColors.wight,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          color: AppColors.wight,
        ),
        unselectedLabelColor: AppColors.gray,
        tabs: tabs,
      ),
    );
  }
}
