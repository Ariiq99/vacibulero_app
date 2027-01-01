import '../data/sentence_variants.dart';
import 'sentence_pair.dart';

enum WordStatus { learning, review, mastered }

class WordEntry {
  final String word;
  final String pos;
  final String meaningId;
  final String ipa;
  final String audioUrl;
  final String example;
  final String exampleId;
  final WordStatus status;
  final bool priority;
  final DateTime createdAt;
  final int step; // consecutive correct reviews, 0..3 (3 = mastered)
  final DateTime? dueAt;
  final List<SentencePair> extraSentences; // extra examples from the dictionary
  final List<int> usedSentences; // indexes into allSentences, oldest first

  const WordEntry({
    required this.word,
    required this.pos,
    required this.meaningId,
    required this.createdAt,
    this.ipa = '',
    this.audioUrl = '',
    this.example = '',
    this.exampleId = '',
    this.status = WordStatus.learning,
    this.priority = false,
    this.step = 0,
    this.dueAt,
    this.extraSentences = const [],
    this.usedSentences = const [],
  });

  /// Original example first, then dictionary extras, then curated variants.
  List<SentencePair> get allSentences {
    final seen = <String>{};
    final list = <SentencePair>[];
    void add(SentencePair s) {
      if (s.en.isNotEmpty && seen.add(s.en.toLowerCase())) list.add(s);
    }

    add(SentencePair(example, exampleId));
    for (final s in extraSentences) {
      add(s);
    }
    for (final s in kSentenceVariants[word] ?? const <SentencePair>[]) {
      add(s);
    }
    return list;
  }

  WordEntry copyWith({
    WordStatus? status,
    bool? priority,
    int? step,
    DateTime? dueAt,
    bool clearDue = false,
    List<int>? usedSentences,
  }) {
    return WordEntry(
      word: word,
      pos: pos,
      meaningId: meaningId,
      ipa: ipa,
      audioUrl: audioUrl,
      example: example,
      exampleId: exampleId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      step: step ?? this.step,
      dueAt: clearDue ? null : (dueAt ?? this.dueAt),
      extraSentences: extraSentences,
      usedSentences: usedSentences ?? this.usedSentences,
    );
  }

  Map<String, dynamic> toJson() => {
        'word': word,
        'pos': pos,
        'meaningId': meaningId,
        'ipa': ipa,
        'audioUrl': audioUrl,
        'example': example,
        'exampleId': exampleId,
        'status': status.name,
        'priority': priority,
        'createdAt': createdAt.toIso8601String(),
        'step': step,
        'dueAt': dueAt?.toIso8601String(),
        'extraSentences': extraSentences.map((s) => s.toJson()).toList(),
        'usedSentences': usedSentences,
      };

  factory WordEntry.fromJson(Map<String, dynamic> j) => WordEntry(
        word: j['word'] as String,
        pos: (j['pos'] ?? 'word') as String,
        meaningId: (j['meaningId'] ?? '') as String,
        ipa: (j['ipa'] ?? '') as String,
        audioUrl: (j['audioUrl'] ?? '') as String,
        example: (j['example'] ?? '') as String,
        exampleId: (j['exampleId'] ?? '') as String,
        status: WordStatus.values.byName((j['status'] ?? 'learning') as String),
        priority: (j['priority'] ?? false) as bool,
        createdAt: DateTime.parse(j['createdAt'] as String),
        step: (j['step'] ?? 0) as int,
        dueAt: j['dueAt'] == null ? null : DateTime.parse(j['dueAt'] as String),
        extraSentences: ((j['extraSentences'] ?? []) as List<dynamic>)
            .map((e) => SentencePair.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        usedSentences: ((j['usedSentences'] ?? []) as List<dynamic>).map((e) => e as int).toList(),
      );
}
