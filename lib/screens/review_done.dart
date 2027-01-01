import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import '../services/sound_service.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

/// Result of a Review time session. Gems and streak are granted once.
class ReviewDone extends StatefulWidget {
  final int correct;
  final int total;
  final bool rewards;
  const ReviewDone({super.key, required this.correct, required this.total, required this.rewards});

  @override
  State<ReviewDone> createState() => _ReviewDoneState();
}

class _ReviewDoneState extends State<ReviewDone> {
  ReviewReward? _reward;

  @override
  void initState() {
    super.initState();
    if (widget.rewards) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final r = await context.read<ProgressViewModel>().completeReview();
        SoundService.reward();
        if (mounted) setState(() => _reward = r);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final pr = context.watch<ProgressViewModel>();
    final mastered = vm.count((w) => w.status == WordStatus.mastered);
    final stage = ProgressViewModel.stageFor(pr.growthPoints(mastered));
    final r = _reward;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Elephant(size: 130, stage: stage),
              const SizedBox(height: 8),
              Text('REVIEW COMPLETE', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
              const Text('Lovely work!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${widget.correct} of ${widget.total} words correct', style: const TextStyle(fontSize: 16)),
              Text('You showed up for yourself today.', style: TextStyle(color: context.c.mute)),
              const SizedBox(height: 16),
              if (r != null)
                Row(
                  children: [
                    Expanded(
                      child: VaciCard(
                        child: Column(children: [
                          Text('+${r.gems} 💎', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                          Text('${pr.gems} total', style: TextStyle(color: context.c.mute, fontSize: 12)),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: VaciCard(
                        child: Column(children: [
                          Text('🔥 ${r.streak}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                          Text(r.streakIncreased ? 'day streak, +1' : 'day streak', style: TextStyle(color: context.c.mute, fontSize: 12)),
                        ]),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              PrimaryButton(label: 'Back to Home', onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}
