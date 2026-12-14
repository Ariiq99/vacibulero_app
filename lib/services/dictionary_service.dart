import 'dart:convert';

import 'package:http/http.dart' as http;

class LookupResult {
  final String pos;
  final String ipa;
  final String audioUrl;
  final String example;
  final String meaningId;
  final String exampleId;

  const LookupResult({
    required this.pos,
    required this.ipa,
    required this.audioUrl,
    required this.example,
    required this.meaningId,
    required this.exampleId,
  });
}

/// Looks up a word: part of speech, IPA, audio and example from
/// dictionaryapi.dev, and Indonesian translations from MyMemory.
/// Every call fails soft so the app still saves the word offline.
class DictionaryService {
  static const _timeout = Duration(seconds: 8);

  Future<LookupResult> lookup(String word) async {
    var pos = 'word';
    var ipa = '';
    var audio = '';
    var example = '';

    try {
      final r = await http
          .get(Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(word)}'))
          .timeout(_timeout);
      if (r.statusCode == 200) {
        final list = jsonDecode(r.body) as List<dynamic>;
        final entry = list.first as Map<String, dynamic>;
        ipa = (entry['phonetic'] ?? '') as String;
        for (final p in (entry['phonetics'] ?? []) as List<dynamic>) {
          final m = p as Map<String, dynamic>;
          if (ipa.isEmpty && (m['text'] ?? '').toString().isNotEmpty) ipa = m['text'] as String;
          if (audio.isEmpty && (m['audio'] ?? '').toString().isNotEmpty) audio = m['audio'] as String;
        }
        final meanings = (entry['meanings'] ?? []) as List<dynamic>;
        if (meanings.isNotEmpty) {
          pos = ((meanings.first as Map<String, dynamic>)['partOfSpeech'] ?? 'word') as String;
          for (final m in meanings) {
            for (final d in ((m as Map<String, dynamic>)['definitions'] ?? []) as List<dynamic>) {
              final ex = ((d as Map<String, dynamic>)['example'] ?? '') as String;
              if (example.isEmpty && ex.isNotEmpty) example = ex;
            }
          }
        }
      }
    } catch (_) {
      // offline or unknown word: keep defaults
    }

    final meaningId = await _translate(word);
    final exampleId = example.isEmpty ? '' : await _translate(example);

    return LookupResult(
      pos: pos,
      ipa: ipa,
      audioUrl: audio,
      example: example,
      meaningId: meaningId.isEmpty ? 'Meaning coming soon' : meaningId,
      exampleId: exampleId,
    );
  }

  Future<String> _translate(String text) async {
    try {
      final uri = Uri.https('api.mymemory.translated.net', '/get', {'q': text, 'langpair': 'en|id'});
      final r = await http.get(uri).timeout(_timeout);
      if (r.statusCode != 200) return '';
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      final t = ((data['responseData'] ?? {}) as Map<String, dynamic>)['translatedText'];
      return (t ?? '').toString().trim().toLowerCase() == text.trim().toLowerCase() ? '' : (t ?? '').toString();
    } catch (_) {
      return '';
    }
  }
}
