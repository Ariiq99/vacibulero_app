import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/study_word.dart';
import '../models/word_entry.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';
import '../widgets/quiz_page.dart';

/// Review time session: up to 5 due words (or one word via "Practice").
class ReviewQuizScreen extends StatefulWidget {
  final String? word;
  const ReviewQuizScreen({super.key, this.word});

  @override
  State<ReviewQuizScreen> createState() => _ReviewQuizScreenState();
}

class _ReviewQuizScreenState extends State<ReviewQuizScreen> {
  late final List<WordEntry> _entries;
  late final List<StudyWord> _pool;

  @override
  void initState() {
    super.initState();
    final vm = context.read<WordsViewModel>();
    final single = widget.word == null ? null : vm.byWord(widget.word!);
    _entries = single != null ? [single] : vm.dueWords.take(5).toList();
    _pool = vm.all.map((e) => e.toStudy()).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_entries.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing to review right now.')),
      );
    }
    final vm = context.read<WordsViewModel>();
    return QuizPage(
      title: 'Review time',
      items: _entries.map((e) => e.toStudy()).toList(),
      pool: _pool,
      requeueWrong: false,
      onAnswered: (w, ok) => vm.recordReview(w.word, ok),
      doneBuilder: (c, correct, total) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Elephant(size: 120),
                const SizedBox(height: 8),
                const Text('REVIEW COMPLETE', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w800, fontSize: 12)),
                const Text('Lovely work!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('$correct of $total words correct', style: const TextStyle(fontSize: 16)),
                const Text('You showed up for yourself today.', style: TextStyle(color: VaciColors.mute)),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Back to Home', onPressed: () => c.go('/home')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
