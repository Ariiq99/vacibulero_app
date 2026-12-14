import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VaciColors {
  static const bg = Color(0xFFF4F1EA);
  static const card = Colors.white;
  static const ink = Color(0xFF2B3A42);
  static const mute = Color(0xFF667A82);
  static const pri = Color(0xFF3F7F76);
  static const soft = Color(0xFFDCEBE7);
  static const acc = Color(0xFFE9A27E);
  static const ok = Color(0xFF5E9C70);
  static const bad = Color(0xFFC9755F);
  static const line = Color(0xFFE4DFD3);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: VaciColors.pri),
    scaffoldBackgroundColor: VaciColors.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: VaciColors.ink,
      displayColor: VaciColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: VaciColors.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

TextStyle quoteStyle() => GoogleFonts.caveat(
      fontSize: 27,
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: VaciColors.ink,
    );
