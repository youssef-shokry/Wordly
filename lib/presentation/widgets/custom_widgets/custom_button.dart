import 'package:flutter/material.dart';

/// Full-width rounded button. Used by Edit Profile and the login screen.
class CustomButton extends StatelessWidget {
  /// Text shown inside the button.
  final String textButton;

  /// Text style of the label.
  final TextStyle font;

  /// Fill color of the button.
  final Color backGroundColor;

  /// Called when the button is tapped. Optional so old usages keep working
  /// (the button then simply does nothing).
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
