import 'package:flutter/material.dart';
import '../../utils/app_styles.dart';

class DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final IconThemeData? iconTheme;
  final Color? color;
  final TextStyle? textStyle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  const DrawerItem({
    super.key,
    required this.icon,
    required this.title,
    this.selected = false,
    this.iconTheme,
    this.color,
    this.textStyle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? AppStyles.blackInterSemiBoldBlack14;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        selected: selected,
        selectedTileColor: const Color(0xFF2563EB),
        onTap: onTap,
        leading: Icon(icon, color: selected ? Colors.white : color),
        title: Text(
          title,
          style: selected ? style.copyWith(color: Colors.white) : style,
        ),
        trailing: trailing,
      ),
    );
  }
}
