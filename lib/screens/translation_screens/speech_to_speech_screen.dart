import 'package:flutter/material.dart';

class SpeechToSpeechScreen extends StatefulWidget {
  const SpeechToSpeechScreen({super.key});

  @override
  State<SpeechToSpeechScreen> createState() => _SpeechToSpeechScreenState();
}

class _SpeechToSpeechScreenState extends State<SpeechToSpeechScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Speech"));
  }
}
