import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';

class VaciCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets padding;
  const VaciCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.c.card,
        borderRadius: BorderRadius.circular(20),
        border: color == null ? Border.all(color: context.c.line) : null,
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
    final c = context.c;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ghost ? c.card : c.pri,
          foregroundColor: ghost ? c.ink : c.onPri,
          disabledBackgroundColor: c.line,
          disabledForegroundColor: c.mute,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: ghost ? BorderSide(color: c.line) : BorderSide.none,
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
    final c = context.c;
    final (label, bg, fg) = switch (status) {
      WordStatus.mastered => ('Mastered', c.ok, c.onOk),
      WordStatus.review => ('Needs review', c.acc, const Color(0xFF3A2415)),
      WordStatus.learning => ('Learning', c.soft, c.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
