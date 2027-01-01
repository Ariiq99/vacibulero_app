import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_entry.dart';

/// Local persistence for Sprint 1. Replace with a Supabase-backed
/// implementation later (PB-01) without touching the view models.
/// Set to false to start every new account with an empty Treasury.
const kSeedDemoWords = true;

class WordRepository {
  /// Data is stored per account, so two users on one phone never mix words.
  final String userKey;
  WordRepository({this.userKey = 'guest'});

  String get _key => 'vaci_words_v1_$userKey';
  String get _seededKey => 'vaci_seeded_v1_$userKey';

  Future<List<WordEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_seededKey) ?? false)) {
      final seed = kSeedDemoWords ? _seed() : <WordEntry>[];
      await save(seed);
      await prefs.setBool(_seededKey, true);
      return seed;
    }
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List<dynamic>)
        .map((e) => WordEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Clears this account's words and the seeded flag; load() then re-seeds.
  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_seededKey);
  }

  Future<void> save(List<WordEntry> words) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(words.map((w) => w.toJson()).toList()));
  }

  List<WordEntry> _seed() {
    final now = DateTime.now();
    WordEntry w(String word, String pos, String id, String ex, String exId, WordStatus s, int daysAgo,
            {bool pri = false}) =>
        WordEntry(
          word: word,
          pos: pos,
          meaningId: id,
          example: ex,
          exampleId: exId,
          status: s,
          priority: pri,
          createdAt: now.subtract(Duration(days: daysAgo)),
        );
    return [
      w('adapt', 'verb', 'menyesuaikan diri', 'It takes time to adapt to a new city.', 'Butuh waktu untuk menyesuaikan diri di kota baru.', WordStatus.review, 6),
      w('endeavor', 'noun', 'usaha, upaya', 'Learning a language is a worthy endeavor.', 'Belajar bahasa adalah usaha yang berharga.', WordStatus.learning, 5),
      w('ordinary', 'adjective', 'biasa', 'It was an ordinary Tuesday until the call came.', 'Itu Selasa yang biasa sampai telepon itu datang.', WordStatus.mastered, 9),
      w('reluctant', 'adjective', 'enggan', 'He was reluctant to leave the quiet café.', 'Dia enggan meninggalkan kafe yang tenang itu.', WordStatus.review, 4, pri: true),
      w('resilient', 'adjective', 'tangguh', 'She stayed resilient after a difficult week.', 'Dia tetap tangguh setelah minggu yang sulit.', WordStatus.review, 3, pri: true),
      w('mindful', 'adjective', 'penuh perhatian', 'Be mindful of how you spend slow mornings.', 'Perhatikan bagaimana kamu menghabiskan pagi yang santai.', WordStatus.review, 2),
    ];
  }
}
