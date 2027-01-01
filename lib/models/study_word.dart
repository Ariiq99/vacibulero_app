import 'word_entry.dart';

/// A word used in Explore cards and quiz questions.
/// [example] is the sentence shown for this question; [sentenceIndex] tells
/// the review logic which of the word's sentences that was.
class StudyWord {
  final String word;
  final String pos;
  final String meaningId;
  final String ipa;
  final String example;
  final String exampleId;
  final int sentenceIndex;

  const StudyWord({
    required this.word,
    required this.pos,
    required this.meaningId,
    this.ipa = '',
    this.example = '',
    this.exampleId = '',
    this.sentenceIndex = 0,
  });
}

extension WordEntryStudy on WordEntry {
  StudyWord toStudy() => StudyWord(
        word: word,
        pos: pos,
        meaningId: meaningId,
        ipa: ipa,
        example: example,
        exampleId: exampleId,
      );
}
