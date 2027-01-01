import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/explore_content.dart';
import '../models/study_word.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';
import '../widgets/quiz_page.dart';
import '../widgets/speak_button.dart';

/// Flip cards for one theme + level, then a quick review (PB-07).
/// Correct answers are saved to the Treasury; wrong ones repeat until right.
class FlashcardScreen extends StatefulWidget {
  final int theme;
  final int level;
  const FlashcardScreen({super.key, required this.theme, required this.level});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late final List<StudyWord> _words = exploreThemes[widget.theme].levels[widget.level];
  int _i = 0;
  bool _flipped = false;
  bool _quiz = false;

  void _next() {
    setState(() {
      if (_i + 1 < _words.length) {
        _i++;
        _flipped = false;
      } else {
        _quiz = true;
      }
    });
  }

  Widget _front(StudyWord w) => Column(
        key: const ValueKey('front'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('A WORD FOR YOUR WORLD',
              style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 11)),
          const SizedBox(height: 6),
          Text(w.word, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          if (w.ipa.isNotEmpty) Text(w.ipa, style: TextStyle(color: context.c.pri, fontWeight: FontWeight.w700)),
          Text(w.pos, style: TextStyle(color: context.c.mute)),
          const SizedBox(height: 10),
          SpeakButton(text: w.word),
          const SizedBox(height: 24),
          Icon(Icons.touch_app_outlined, size: 40, color: context.c.pri),
          Text('Tap to reveal · Ketuk untuk melihat arti', style: TextStyle(color: context.c.mute, fontSize: 12)),
        ],
      );

  Widget _back(StudyWord w) => Column(
        key: const ValueKey('back'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(w.word, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text([w.pos, if (w.ipa.isNotEmpty) w.ipa].join(' · '), style: TextStyle(color: context.c.pri)),
              const SizedBox(width: 8),
              SpeakButton(text: w.word),
            ],
          ),
          const SizedBox(height: 10),
          Text(w.meaningId, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: context.c.bg, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('“${w.example}”'),
                Text(w.exampleId, style: TextStyle(color: context.c.mute, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (_quiz) {
      final words = context.read<WordsViewModel>();
      final progress = context.read<ProgressViewModel>();
      return QuizPage(
        title: 'Quick review',
        items: _words,
        pool: _words,
        requeueWrong: true,
        onAnswered: (w, ok) async {
          progress.onAnswer(ok);
          if (ok) {
            final added = await words.saveExploreWord(w);
            if (added) progress.onWordSaved();
          }
        },
        doneBuilder: (c, correct, total) => Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Elephant(size: 120),
                  const SizedBox(height: 8),
                  Text('WELL DONE', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
                  Text('$total new words learned', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('They’re all saved in your Treasury now.', style: TextStyle(color: context.c.mute)),
                  const SizedBox(height: 20),
                  PrimaryButton(label: 'View Treasury', onPressed: () => c.go('/treasury')),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final w = _words[_i];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: Text('${exploreThemes[widget.theme].name} · Level ${widget.level + 1}',
            style: TextStyle(fontSize: 14, color: context.c.mute)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${_i + 1} / ${_words.length}', style: TextStyle(color: context.c.mute))),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _i / _words.length,
                minHeight: 8,
                backgroundColor: context.c.line,
                color: context.c.pri,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _flipped = !_flipped),
                child: VaciCard(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: double.infinity,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: _flipped ? _back(w) : _front(w),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_flipped) PrimaryButton(label: _i + 1 < _words.length ? 'Next →' : 'Start review →', onPressed: _next),
          ],
        ),
      ),
    );
  }
}
