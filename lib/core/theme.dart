import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Light and dark color palettes. Read them anywhere with `context.c`.
@immutable
class VaciPalette extends ThemeExtension<VaciPalette> {
  final Color bg, card, ink, mute, pri, onPri, soft, acc, ok, onOk, bad, line;

  const VaciPalette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.pri,
    required this.onPri,
    required this.soft,
    required this.acc,
    required this.ok,
    required this.onOk,
    required this.bad,
    required this.line,
  });

  static const light = VaciPalette(
    bg: Color(0xFFF4F1EA),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF2B3A42),
    mute: Color(0xFF667A82),
    pri: Color(0xFF3F7F76),
    onPri: Color(0xFFFFFFFF),
    soft: Color(0xFFDCEBE7),
    acc: Color(0xFFE9A27E),
    ok: Color(0xFF5E9C70),
    onOk: Color(0xFFFFFFFF),
    bad: Color(0xFFC9755F),
    line: Color(0xFFE4DFD3),
  );

  static const dark = VaciPalette(
    bg: Color(0xFF16212B),
    card: Color(0xFF1F2E3A),
    ink: Color(0xFFEAF0EE),
    mute: Color(0xFF9DB0B5),
    pri: Color(0xFF7FBDB3),
    onPri: Color(0xFF10222A),
    soft: Color(0xFF27403F),
    acc: Color(0xFFF0A57F),
    ok: Color(0xFF86C69A),
    onOk: Color(0xFF10222A),
    bad: Color(0xFFE39A85),
    line: Color(0xFF2C3E4A),
  );

  @override
  VaciPalette copyWith({
    Color? bg, Color? card, Color? ink, Color? mute, Color? pri, Color? onPri,
    Color? soft, Color? acc, Color? ok, Color? onOk, Color? bad, Color? line,
  }) =>
      VaciPalette(
        bg: bg ?? this.bg, card: card ?? this.card, ink: ink ?? this.ink, mute: mute ?? this.mute,
        pri: pri ?? this.pri, onPri: onPri ?? this.onPri, soft: soft ?? this.soft, acc: acc ?? this.acc,
        ok: ok ?? this.ok, onOk: onOk ?? this.onOk, bad: bad ?? this.bad, line: line ?? this.line,
      );

  @override
  VaciPalette lerp(ThemeExtension<VaciPalette>? other, double t) {
    if (other is! VaciPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return VaciPalette(
      bg: l(bg, other.bg), card: l(card, other.card), ink: l(ink, other.ink), mute: l(mute, other.mute),
      pri: l(pri, other.pri), onPri: l(onPri, other.onPri), soft: l(soft, other.soft), acc: l(acc, other.acc),
      ok: l(ok, other.ok), onOk: l(onOk, other.onOk), bad: l(bad, other.bad), line: l(line, other.line),
    );
  }
}

extension VaciContext on BuildContext {
  VaciPalette get c => Theme.of(this).extension<VaciPalette>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? VaciPalette.dark : VaciPalette.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: VaciPalette.light.pri, brightness: brightness),
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
  );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(bodyColor: p.ink, displayColor: p.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

TextStyle quoteStyle(BuildContext context) => GoogleFonts.caveat(
      fontSize: 27,
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: context.c.ink,
    );
