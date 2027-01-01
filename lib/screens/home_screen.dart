import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final pr = context.watch<ProgressViewModel>();
    final due = vm.dueWords.length;
    final mastered = vm.count((w) => w.status == WordStatus.mastered);
    final points = pr.growthPoints(mastered);
    final stage = ProgressViewModel.stageFor(points);
    final next = ProgressViewModel.nextThreshold(stage);
    final weekly = pr.weeklyCount;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🔥 ${pr.streak} streak', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w700)),
              Text('💎 ${pr.gems}', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Elephant(size: 96, stage: stage),
              const SizedBox(width: 8),
              Expanded(child: Text('Like memories, you will never forget it.', style: quoteStyle(context))),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push('/mascot'),
            child: VaciCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${ProgressViewModel.stageNames[stage - 1]} elephant',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(next == null ? 'Fully grown' : 'Growth $points / $next',
                          style: TextStyle(color: context.c.mute, fontSize: 12)),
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
                  Text(
                    next == null
                        ? 'Your elephant is at its biggest. Keep it happy!'
                        : '${next - points} more points to grow. Points = mastered words + streak days.',
                    style: TextStyle(color: context.c.mute, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          VaciCard(
            color: context.c.soft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('REVIEW TIME', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                Text('$due', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800)),
                Text(due == 0 ? 'All caught up 🌿' : 'words to review',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(due == 0 ? 'Rest well. Your next words will be ready soon.' : '$due kata perlu diulang',
                    style: TextStyle(color: context.c.mute, fontSize: 12)),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Start review',
                  onPressed: due == 0 ? null : () => context.push('/review'),
                ),
              ],
            ),
          ),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weekly goal', style: TextStyle(fontWeight: FontWeight.w800)),
                    Text('$weekly / ${ProgressViewModel.weeklyGoal} words',
                        style: TextStyle(color: context.c.mute, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (weekly / ProgressViewModel.weeklyGoal).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: context.c.line,
                    color: context.c.pri,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weekly >= ProgressViewModel.weeklyGoal
                      ? 'Goal reached. Lovely!'
                      : '${ProgressViewModel.weeklyGoal - weekly} more words. Small steps still count.',
                  style: TextStyle(color: context.c.mute, fontSize: 12),
                ),
              ],
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push('/add'),
            child: VaciCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Found a new word? Keep it.', style: TextStyle(fontWeight: FontWeight.w800)),
                  Text('Tap + below, from any tab.', style: TextStyle(color: context.c.mute)),
                ],
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go('/treasury'),
            child: VaciCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${vm.all.length} words in your Treasury', style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('View →', style: TextStyle(color: context.c.pri, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
