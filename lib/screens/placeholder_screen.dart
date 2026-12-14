import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/elephant.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String note;
  const PlaceholderScreen({super.key, required this.title, required this.note});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Elephant(size: 110),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(note, style: const TextStyle(color: VaciColors.mute)),
          ],
        ),
      ),
    );
  }
}
