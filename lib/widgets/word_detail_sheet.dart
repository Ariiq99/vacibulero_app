import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/words_viewmodel.dart';
import 'common.dart';
import 'speak_button.dart';

/// Detail bottom sheet. Closes with the X button or by tapping outside.
class WordDetailSheet extends StatelessWidget {
  final String word;
  const WordDetailSheet({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final w = vm.byWord(word);
    if (w == null) return const SizedBox.shrink();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('WORD DETAILS',
                    style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
                IconButton(
                  icon: Icon(Icons.close, color: context.c.mute),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text(w.word, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            Row(
              children: [
                Flexible(
                  child: Text(
                    [w.pos, if (w.ipa.isNotEmpty) w.ipa, if (w.priority) '⭐ Priority'].join(' · '),
                    style: TextStyle(color: context.c.pri, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                SpeakButton(text: w.word),
              ],
            ),
            const SizedBox(height: 6),
            Text(w.meaningId, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (w.example.isNotEmpty)
              VaciCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('IN A SENTENCE · DALAM KALIMAT',
                        style: TextStyle(color: context.c.mute, fontSize: 11, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('“${w.example}”'),
                    if (w.exampleId.isNotEmpty)
                      Text(w.exampleId, style: TextStyle(color: context.c.mute, fontSize: 12)),
                  ],
                ),
              ),
            Row(
              children: [
                StatusChip(w.status),
                const SizedBox(width: 10),
                Text('Review progress: ${w.step} / 3', style: TextStyle(color: context.c.mute, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: w.priority ? 'Remove ⭐' : '⭐ Priority',
                    ghost: true,
                    onPressed: () => context.read<WordsViewModel>().togglePriority(w.word),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Practice',
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.push(Uri(path: '/review/quiz', queryParameters: {'word': w.word}).toString());
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
