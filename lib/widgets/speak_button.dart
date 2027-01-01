import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/pronouncer.dart';

/// Small "Listen" chip that speaks [text] in English.
class SpeakButton extends StatelessWidget {
  final String text;
  const SpeakButton({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: () => Pronouncer.speak(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: context.c.soft, borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.volume_up_outlined, size: 16, color: context.c.pri),
            const SizedBox(width: 4),
            Text('Listen', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.c.ink)),
          ],
        ),
      ),
    );
  }
}
