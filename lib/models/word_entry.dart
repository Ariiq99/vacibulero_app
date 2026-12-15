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
  final int step; // review step 0..3 (used from Sprint 2)
  final DateTime? dueAt;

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
  });

  WordEntry copyWith({WordStatus? status, bool? priority, int? step, DateTime? dueAt, bool clearDue = false}) {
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
      );
}
