import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String textButton;
  final TextStyle font;
  final Color backGroundColor;
  final VoidCallback? onPressed;

  const CustomButton({
    super.key,
    required this.textButton,
    required this.backGroundColor,
    required this.font,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backGroundColor,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),

      onPressed: onPressed ?? () {},
      child: Text(textButton, style: font),
    );
  }
}
