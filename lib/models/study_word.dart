import 'word_entry.dart';

/// A word used in Explore cards and quiz questions.
class StudyWord {
  final String word;
  final String pos;
  final String meaningId;
  final String example;
  final String exampleId;

  const StudyWord({
    required this.word,
    required this.pos,
    required this.meaningId,
    this.example = '',
    this.exampleId = '',
  });
}

extension WordEntryStudy on WordEntry {
  StudyWord toStudy() => StudyWord(
        word: word,
        pos: pos,
        meaningId: meaningId,
        example: example,
        exampleId: exampleId,
      );
}
