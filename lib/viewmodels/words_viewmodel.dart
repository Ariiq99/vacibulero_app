import 'package:flutter/foundation.dart';

import '../data/word_repository.dart';
import '../models/sentence_pair.dart';
import '../models/study_word.dart';
import '../models/word_entry.dart';
import '../services/cloud_store.dart';
import '../services/dictionary_service.dart';

enum WordFilter { all, priority, review, mastered }

enum WordSort { az, newest }

enum AddOutcome { added, duplicate, empty }

class AddResult {
  final AddOutcome outcome;
  final WordEntry? entry;
  const AddResult(this.outcome, [this.entry]);
}

/// Picks which sentence a word shows in its next review: the first variant
/// not used yet; when all are used, the least recently used one.
int nextSentenceIndex(WordEntry w) {
  final n = w.allSentences.length;
  if (n <= 1) return 0;
  for (var i = 1; i < n; i++) {
    if (!w.usedSentences.contains(i)) return i;
  }
  final valid = w.usedSentences.where((i) => i < n).toList();
  return valid.isEmpty ? 0 : valid.first;
}

class WordsViewModel extends ChangeNotifier {
  WordsViewModel({CloudStore? cloud}) : _cloud = cloud;

  final CloudStore? _cloud;
  WordRepository _repo = WordRepository();
  final DictionaryService _dictionary = DictionaryService();

  List<WordEntry> _words = [];
  bool loaded = false;
  String query = '';
  WordFilter filter = WordFilter.all;
  WordSort sort = WordSort.az;

  String? _boundUser;
  bool _hasBound = false;

  /// Review schedule: first review after 3 days, then 7, then 14.
  /// Three correct reviews in a row make a word "mastered".
  /// For a quick demo you can shorten these, e.g. Duration(minutes: 1).
  static const reviewIntervals = [Duration(days: 3), Duration(days: 7), Duration(days: 14)];

  /// Switches the Treasury to the signed-in account (or guest when null).
  void bindUser(String? userId) {
    if (_hasBound && _boundUser == userId) return;
    _hasBound = true;
    _boundUser = userId;
    _repo = WordRepository(userKey: userId ?? 'guest');
    _words = [];
    loaded = false;
    load();
  }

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

  WordEntry? byWord(String word) {
    for (final w in _words) {
      if (w.word == word) return w;
    }
    return null;
  }

  Future<void> load() async {
    final bound = _boundUser;
    _words = await _repo.load();
    loaded = true;
    notifyListeners();

    final cloud = _cloud;
    if (cloud == null || bound == null) return;
    final row = await cloud.fetch(bound);
    if (bound != _boundUser) return;
    final remote = row?['words'];
    if (remote is List) {
      _words = remote.map((e) => WordEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      await _repo.save(_words);
      notifyListeners();
    } else {
      await cloud.push(bound, {'words': _words.map((w) => w.toJson()).toList()});
    }
  }

  Future<void> _persist() async {
    await _repo.save(_words);
    final uid = _boundUser;
    if (uid != null) {
      _cloud?.push(uid, {'words': _words.map((w) => w.toJson()).toList()});
    }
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
      extraSentences: found.extra,
      createdAt: DateTime.now(),
      dueAt: DateTime.now().add(reviewIntervals[0]),
    );
    _words = [..._words, entry];
    await _persist();
    notifyListeners();
    return AddResult(AddOutcome.added, entry);
  }

  /// Saves a word learned in Explore. Returns false if it already existed.
  Future<bool> saveExploreWord(StudyWord s) async {
    if (byWord(s.word) != null) return false;
    final now = DateTime.now();
    _words = [
      ..._words,
      WordEntry(
        word: s.word,
        pos: s.pos,
        meaningId: s.meaningId,
        ipa: s.ipa,
        example: s.example,
        exampleId: s.exampleId,
        createdAt: now,
        dueAt: now.add(reviewIntervals[0]),
      ),
    ];
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> togglePriority(String word) async {
    _words = [
      for (final w in _words) w.word == word ? w.copyWith(priority: !w.priority) : w,
    ];
    await _persist();
    notifyListeners();
  }

  /// Builds the question for a review: a sentence the word has not shown yet.
  StudyWord studyForReview(WordEntry w) {
    final sentences = w.allSentences;
    final idx = nextSentenceIndex(w);
    final s = idx < sentences.length ? sentences[idx] : SentencePair(w.example, w.exampleId);
    return StudyWord(
      word: w.word,
      pos: w.pos,
      meaningId: w.meaningId,
      ipa: w.ipa,
      example: s.en,
      exampleId: s.id,
      sentenceIndex: idx,
    );
  }

  Future<void> recordReview(String word, bool correct, {int? sentenceIndex}) async {
    final w = byWord(word);
    if (w == null) return;
    final now = DateTime.now();
    final used = sentenceIndex == null
        ? w.usedSentences
        : [...w.usedSentences.where((i) => i != sentenceIndex), sentenceIndex];
    final WordEntry updated;
    if (correct) {
      final step = w.step + 1;
      updated = step >= 3
          ? w.copyWith(status: WordStatus.mastered, step: 3, clearDue: true, usedSentences: used)
          : w.copyWith(status: WordStatus.learning, step: step, dueAt: now.add(reviewIntervals[step]), usedSentences: used);
    } else {
      updated = w.copyWith(
        status: WordStatus.review,
        step: w.step > 0 ? w.step - 1 : 0,
        clearDue: true,
        usedSentences: used,
      );
    }
    _words = [for (final e in _words) e.word == word ? updated : e];
    await _persist();
    notifyListeners();
  }

  /// Restores the six demo words for this account (used before demos and tests).
  Future<void> resetDemo() async {
    await _repo.reset();
    _words = await _repo.load();
    await _persist();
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
