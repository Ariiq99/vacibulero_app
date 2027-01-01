import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../models/word_entry.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class ReviewIntroScreen extends StatelessWidget {
  const ReviewIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final guideId = context.watch<SettingsViewModel>().guideId;
    final pr = context.watch<ProgressViewModel>();
    final due = vm.dueWords;
    final session = due.take(5).toList();
    final stage = ProgressViewModel.stageFor(pr.growthPoints(vm.count((w) => w.status == WordStatus.mastered)));
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop())),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(child: Elephant(size: 100, stage: stage)),
          const SizedBox(height: 6),
          Center(child: Text('REVIEW TIME', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12))),
          Center(child: Text('${due.length}', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800))),
          const Center(child: Text('words to review', style: TextStyle(fontWeight: FontWeight.w800))),
          Center(child: Text('${due.length} kata perlu diulang', style: TextStyle(color: context.c.mute, fontSize: 12))),
          const SizedBox(height: 16),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(guideId ? 'Apa itu Review time?' : 'What is Review time?',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  guideId
                      ? 'Mengulang kata yang hampir terlupa, sebentar tiap hari. Kata yang sudah kamu kuasai istirahat dulu sampai waktunya. Tiap pengulangan memakai kalimat yang berbeda.'
                      : 'A short daily practice of the words you’re about to forget. Words you know well rest until they’re due. Each review uses a different sentence.',
                  style: TextStyle(color: context.c.mute, fontSize: 12.5),
                ),
              ],
            ),
          ),
          if (session.isNotEmpty)
            VaciCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final w in session)
                        Chip(label: Text(w.word), backgroundColor: context.c.card, side: BorderSide(color: context.c.line)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('About 3 minutes · overdue words first', style: TextStyle(color: context.c.mute, fontSize: 12)),
                ],
              ),
            ),
          PrimaryButton(
            label: session.isEmpty ? 'All caught up' : 'Start review',
            onPressed: session.isEmpty ? null : () => context.push('/review/quiz'),
          ),
        ],
      ),
    );
  }
}
