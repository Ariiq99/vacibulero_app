import 'package:flutter/foundation.dart';

import '../data/word_repository.dart';
import '../models/study_word.dart';
import '../models/word_entry.dart';
import '../services/dictionary_service.dart';

enum WordFilter { all, priority, review, mastered }

enum WordSort { az, newest }

enum AddOutcome { added, duplicate, empty }

class AddResult {
  final AddOutcome outcome;
  final WordEntry? entry;
  const AddResult(this.outcome, [this.entry]);
}

class WordsViewModel extends ChangeNotifier {
  final WordRepository _repo = WordRepository();
  final DictionaryService _dictionary = DictionaryService();

  List<WordEntry> _words = [];
  bool loaded = false;
  String query = '';
  WordFilter filter = WordFilter.all;
  WordSort sort = WordSort.az;

  List<WordEntry> get all => _words;

  int count(bool Function(WordEntry) test) => _words.where(test).length;

  int get reviewCount => count((w) => w.status == WordStatus.review);

  List<WordEntry> get visible {
    final q = query.trim().toLowerCase();
    final list = _words.where((w) {
      final matchQuery = q.isEmpty || w.word.toLowerCase().contains(q) || w.meaningId.toLowerCase().contains(q);
      final matchFilter = switch (filter) {
        WordFilter.all => true,
        WordFilter.priority => w.priority,
        WordFilter.review => w.status == WordStatus.review,
        WordFilter.mastered => w.status == WordStatus.mastered,
      };
      return matchQuery && matchFilter;
    }).toList();
    list.sort((a, b) => sort == WordSort.az ? a.word.compareTo(b.word) : b.createdAt.compareTo(a.createdAt));
    return list;
  }

  WordEntry? byWord(String word) {
    for (final w in _words) {
      if (w.word == word) return w;
    }
    return null;
  }

  Future<void> load() async {
    _words = await _repo.load();
    loaded = true;
    notifyListeners();
  }

  Future<AddResult> addWord(String raw) async {
    final word = raw.trim().toLowerCase();
    if (word.isEmpty) return const AddResult(AddOutcome.empty);
    if (byWord(word) != null) return const AddResult(AddOutcome.duplicate);

    final found = await _dictionary.lookup(word);
    final entry = WordEntry(
      word: word,
      pos: found.pos,
      meaningId: found.meaningId,
      ipa: found.ipa,
      audioUrl: found.audioUrl,
      example: found.example,
      exampleId: found.exampleId,
      createdAt: DateTime.now(),
    );
    _words = [..._words, entry];
    await _repo.save(_words);
    notifyListeners();
    return AddResult(AddOutcome.added, entry);
  }

  Future<void> togglePriority(String word) async {
    _words = [
      for (final w in _words) w.word == word ? w.copyWith(priority: !w.priority) : w,
    ];
    await _repo.save(_words);
    notifyListeners();
  }

  /// Review schedule: first review after 3 days, then 7, then 14.
  /// Three correct reviews in a row make a word "mastered".
  /// For a quick demo you can shorten these, e.g. Duration(minutes: 1).
  static const reviewIntervals = [Duration(days: 3), Duration(days: 7), Duration(days: 14)];

  List<WordEntry> get dueWords {
    final now = DateTime.now();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    final list = _words.where((w) {
      if (w.status == WordStatus.mastered) return false;
      return w.status == WordStatus.review || (w.dueAt != null && !w.dueAt!.isAfter(now));
    }).toList();
    list.sort((a, b) => (a.dueAt ?? epoch).compareTo(b.dueAt ?? epoch));
    return list;
  }

  Future<void> saveExploreWord(StudyWord s) async {
    if (byWord(s.word) != null) return;
    final now = DateTime.now();
    _words = [
      ..._words,
      WordEntry(
        word: s.word,
        pos: s.pos,
        meaningId: s.meaningId,
        example: s.example,
        exampleId: s.exampleId,
        createdAt: now,
        dueAt: now.add(reviewIntervals[0]),
      ),
    ];
    await _repo.save(_words);
    notifyListeners();
  }

  Future<void> recordReview(String word, bool correct) async {
    final w = byWord(word);
    if (w == null) return;
    final now = DateTime.now();
    final WordEntry updated;
    if (correct) {
      final step = w.step + 1;
      updated = step >= 3
          ? w.copyWith(status: WordStatus.mastered, step: 3, clearDue: true)
          : w.copyWith(status: WordStatus.learning, step: step, dueAt: now.add(reviewIntervals[step]));
    } else {
      updated = w.copyWith(status: WordStatus.review, step: w.step > 0 ? w.step - 1 : 0, clearDue: true);
    }
    _words = [for (final e in _words) e.word == word ? updated : e];
    await _repo.save(_words);
    notifyListeners();
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setFilter(WordFilter f) {
    filter = f;
    notifyListeners();
  }

  void setSort(WordSort s) {
    sort = s;
    notifyListeners();
  }
}
