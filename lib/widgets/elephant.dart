import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Crayon-style mascot. stage: 1 Seedling, 2 Little, 3 Growing, 4 Mighty.
class Elephant extends StatelessWidget {
  final double size;
  final int stage;
  const Elephant({super.key, this.size = 110, this.stage = 2});

  @override
  Widget build(BuildContext context) {
    final extra = StringBuffer();
    if (stage == 1) {
      extra.write('<path d="M62 38v-14M62 30q-10-8-16-2M62 30q10-10 16-2" stroke="#5E9C70" stroke-width="4" fill="none"/>');
    }
    if (stage >= 3) {
      extra.write('<path d="M38 106q24 14 48 0" stroke="#3F7F76" stroke-width="10" fill="none" stroke-linecap="round"/>');
    }
    if (stage >= 4) {
      extra.write('<path d="M44 42l6-20 12 10 12-10 6 20z" fill="#F4C542" stroke="#D99A1A" stroke-width="3"/>');
    }
    final svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 170">
<g fill="#F7CB46" stroke="#D99A1A" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">
<rect x="56" y="118" width="24" height="40" rx="10"/><rect x="118" y="118" width="24" height="40" rx="10"/>
<ellipse cx="102" cy="104" rx="62" ry="44"/><path d="M158 96q22 4 20 28" fill="none"/>
<path d="M34 96q-24 12-14 42q4 12 15 6" fill="none" stroke-width="24"/>
<path d="M34 96q-24 12-14 42q4 12 15 6" fill="none" stroke="#F7CB46" stroke-width="13"/>
<circle cx="62" cy="74" r="38"/><ellipse cx="92" cy="78" rx="22" ry="30" fill="#F2B72E"/></g>
<circle cx="50" cy="66" r="5" fill="#4a3517"/><circle cx="42" cy="84" r="7" fill="#F4A58A" opacity=".75"/>
$extra</svg>''';
    return SvgPicture.string(svg, width: size, height: size * 0.85);
  }
}
