import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class MascotScreen extends StatelessWidget {
  const MascotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final pr = context.watch<ProgressViewModel>();
    final mastered = vm.count((w) => w.status == WordStatus.mastered);
    final points = pr.growthPoints(mastered);
    final stage = ProgressViewModel.stageFor(points);
    final next = ProgressViewModel.nextThreshold(stage);
    return Scaffold(
      appBar: AppBar(title: const Text('Your elephant')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(child: Elephant(size: 190, stage: stage)),
          Center(
            child: Text(ProgressViewModel.stageNames[stage - 1], style: quoteStyle(context).copyWith(fontSize: 34)),
          ),
          Center(
            child: Text('Growth comes from your streak and mastered words.\nTumbuh seiring kamu belajar.',
                textAlign: TextAlign.center, style: TextStyle(color: context.c.mute)),
          ),
          const SizedBox(height: 16),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Growth points', style: TextStyle(fontWeight: FontWeight.w800)),
                    Text(next == null ? '$points' : '$points / $next', style: TextStyle(color: context.c.mute)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: next == null ? 1 : (points / next).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: context.c.line,
                    color: context.c.pri,
                  ),
                ),
                const SizedBox(height: 4),
                Text('$mastered mastered words + ${pr.streak} streak days',
                    style: TextStyle(color: context.c.mute, fontSize: 12)),
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 3 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: stage == i + 1 ? context.c.soft : context.c.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: stage == i + 1 ? context.c.pri : context.c.line, width: 1.5),
                    ),
                    child: Opacity(
                      opacity: stage >= i + 1 ? 1 : 0.4,
                      child: Column(
                        children: [
                          Elephant(size: 52, stage: i + 1),
                          Text(ProgressViewModel.stageNames[i],
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                          Text('${ProgressViewModel.thresholds[i]}+ pts',
                              style: TextStyle(color: context.c.mute, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
