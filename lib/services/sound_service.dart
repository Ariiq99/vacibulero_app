import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Soft synthesized chimes for right/wrong answers. No audio files needed.
class SoundService {
  static bool enabled = true;
  static final AudioPlayer _player = AudioPlayer();
  static final Map<String, Uint8List> _cache = {};

  static Future<void> success() => _play('ok', [523.25, 659.25, 783.99]);
  static Future<void> wrong() => _play('no', [329.63, 261.63]);
  static Future<void> reward() => _play('reward', [523.25, 659.25, 783.99, 1046.5]);

  static Future<void> _play(String key, List<double> notes) async {
    if (!enabled) return;
    try {
      final bytes = _cache.putIfAbsent(key, () => _wav(notes));
      await _player.stop();
      await _player.play(BytesSource(bytes));
    } catch (_) {
      // sound is optional
    }
  }

  static Uint8List _wav(List<double> notes) {
    const rate = 22050;
    const noteGap = 0.16;
    const noteLen = 0.7;
    final gapSamples = (rate * noteGap).round();
    final lenSamples = (rate * noteLen).round();
    final total = gapSamples * (notes.length - 1) + lenSamples;
    final pcm = Int16List(total);
    for (var n = 0; n < notes.length; n++) {
      final start = n * gapSamples;
      for (var i = 0; i < lenSamples && start + i < total; i++) {
        final t = i / rate;
        final env = t < 0.02 ? t / 0.02 : math.exp(-(t - 0.02) * 5.5);
        final v = math.sin(2 * math.pi * notes[n] * t) * env * 0.22;
        pcm[start + i] = (pcm[start + i] + (v * 32767).round()).clamp(-32768, 32767).toInt();
      }
    }
    final out = ByteData(44 + pcm.lengthInBytes);
    void tag(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        out.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    tag(0, 'RIFF');
    out.setUint32(4, 36 + pcm.lengthInBytes, Endian.little);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    out.setUint32(16, 16, Endian.little);
    out.setUint16(20, 1, Endian.little);
    out.setUint16(22, 1, Endian.little);
    out.setUint32(24, rate, Endian.little);
    out.setUint32(28, rate * 2, Endian.little);
    out.setUint16(32, 2, Endian.little);
    out.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    out.setUint32(40, pcm.lengthInBytes, Endian.little);
    for (var i = 0; i < pcm.length; i++) {
      out.setInt16(44 + i * 2, pcm[i], Endian.little);
    }
    return out.buffer.asUint8List();
  }
}
