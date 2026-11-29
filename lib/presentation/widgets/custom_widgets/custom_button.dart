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
        // The button already stretches to full width (minimumSize below),
        // so a small horizontal padding is enough and avoids the text
        // wrapping on narrow phones.
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 16),
        minimumSize: Size(double.infinity, 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),

      onPressed: onPressed ?? () {},
      child: Text(textButton, style: font),
    );
  }
}
