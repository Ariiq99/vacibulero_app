import 'package:flutter_tts/flutter_tts.dart';

/// Speaks English words and sentences with the phone's text-to-speech.
class Pronouncer {
  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;

  static Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      if (!_ready) {
        await _tts.setLanguage('en-US');
        await _tts.setSpeechRate(0.45);
        _ready = true;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // pronunciation is optional
    }
  }
}
