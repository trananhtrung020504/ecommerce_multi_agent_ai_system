import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class TextPrompt extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;
  final ColorScheme colors;
  const TextPrompt({super.key, required this.colors, required this.title,required this.description,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        text: TextSpan(
          text: title,
          style: TextStyle(fontSize: 13, color: colors.onSurface),
          children: [
            TextSpan(
              text: description,
              recognizer: TapGestureRecognizer()..onTap = onTap ,
              style: TextStyle(
                fontSize: 13,
                color: colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
