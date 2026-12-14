import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';

class VaciCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  const VaciCard({
    super.key,
    required this.child,
    this.color = VaciColors.card,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: color == VaciColors.card ? Border.all(color: VaciColors.line) : null,
      ),
      child: child,
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool ghost;
  const PrimaryButton({super.key, required this.label, this.onPressed, this.ghost = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ghost ? Colors.white : VaciColors.pri,
          foregroundColor: ghost ? VaciColors.ink : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: ghost ? const BorderSide(color: VaciColors.line) : BorderSide.none,
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        child: Text(label),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final WordStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      WordStatus.mastered => ('Mastered', VaciColors.ok, Colors.white),
      WordStatus.review => ('Needs review', VaciColors.acc, const Color(0xFF3A2415)),
      WordStatus.learning => ('Learning', VaciColors.soft, VaciColors.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
