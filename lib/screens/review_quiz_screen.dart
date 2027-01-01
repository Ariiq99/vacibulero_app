import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_word.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/quiz_page.dart';
import 'review_done.dart';

/// Review time session: up to 5 due words (or one word via "Practice").
/// Each word shows a sentence it has not used before.
class ReviewQuizScreen extends StatefulWidget {
  final String? word;
  const ReviewQuizScreen({super.key, this.word});

  @override
  State<ReviewQuizScreen> createState() => _ReviewQuizScreenState();
}

class _ReviewQuizScreenState extends State<ReviewQuizScreen> {
  late final List<StudyWord> _items;
  late final List<StudyWord> _pool;
  late final bool _single;

  @override
  void initState() {
    super.initState();
    final vm = context.read<WordsViewModel>();
    final one = widget.word == null ? null : vm.byWord(widget.word!);
    _single = one != null;
    final entries = one != null ? [one] : vm.dueWords.take(5).toList();
    _items = entries.map(vm.studyForReview).toList();
    _pool = vm.all.map((e) => e.toStudy()).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing to review right now.')),
      );
    }
    final vm = context.read<WordsViewModel>();
    final progress = context.read<ProgressViewModel>();
    return QuizPage(
      title: 'Review time',
      items: _items,
      pool: _pool,
      requeueWrong: false,
      onAnswered: (w, ok) {
        vm.recordReview(w.word, ok, sentenceIndex: w.sentenceIndex);
        progress.onAnswer(ok);
      },
      doneBuilder: (c, correct, total) => ReviewDone(correct: correct, total: total, rewards: !_single),
    );
  }
}
