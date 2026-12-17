import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class ReviewIntroScreen extends StatelessWidget {
  const ReviewIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final due = context.watch<WordsViewModel>().dueWords;
    final session = due.take(5).toList();
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop())),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Center(child: Elephant(size: 100)),
          const SizedBox(height: 6),
          const Center(child: Text('REVIEW TIME', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w800, fontSize: 12))),
          Center(child: Text('${due.length}', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800))),
          const Center(child: Text('words to review', style: TextStyle(fontWeight: FontWeight.w800))),
          Center(child: Text('${due.length} kata perlu diulang', style: const TextStyle(color: VaciColors.mute, fontSize: 12))),
          const SizedBox(height: 16),
          const VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Apa itu Review time?', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text(
                  'Mengulang kata yang hampir terlupa, sebentar tiap hari. Kata yang sudah kamu kuasai istirahat dulu sampai waktunya.\n'
                  'A short daily practice of the words you’re about to forget.',
                  style: TextStyle(color: VaciColors.mute, fontSize: 12.5),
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
                        Chip(label: Text(w.word), backgroundColor: Colors.white, side: const BorderSide(color: VaciColors.line)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('About 3 minutes · overdue words first', style: TextStyle(color: VaciColors.mute, fontSize: 12)),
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
