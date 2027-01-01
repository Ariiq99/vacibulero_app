import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import 'common.dart';
import 'elephant.dart';
import 'speak_button.dart';

class NewWordSheet extends StatelessWidget {
  final WordEntry entry;
  final VoidCallback onAnother;
  final VoidCallback onTreasury;
  const NewWordSheet({super.key, required this.entry, required this.onAnother, required this.onTreasury});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Elephant(size: 70),
            const SizedBox(height: 4),
            Text('NEW WORD LEARNED!',
                style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
            Text(entry.word, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    [entry.pos, if (entry.ipa.isNotEmpty) entry.ipa].join(' · '),
                    style: TextStyle(color: context.c.pri, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                SpeakButton(text: entry.word),
              ],
            ),
            const SizedBox(height: 6),
            Text(entry.meaningId,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (entry.example.isNotEmpty)
              VaciCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('IN A SENTENCE · DALAM KALIMAT',
                        style: TextStyle(color: context.c.mute, fontSize: 11, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('“${entry.example}”'),
                    if (entry.exampleId.isNotEmpty)
                      Text(entry.exampleId, style: TextStyle(color: context.c.mute, fontSize: 12)),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(child: PrimaryButton(label: 'Add another', ghost: true, onPressed: onAnother)),
                const SizedBox(width: 10),
                Expanded(child: PrimaryButton(label: 'See Treasury', onPressed: onTreasury)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
