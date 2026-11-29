import 'package:flutter/material.dart';

class TextToTextScreen extends StatefulWidget {
  const TextToTextScreen({super.key});

  @override
  State<TextToTextScreen> createState() => _TextToTextScreenState();
}

class _TextToTextScreenState extends State<TextToTextScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Text to Text Screen"));
  }
}
