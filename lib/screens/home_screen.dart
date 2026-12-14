import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final due = vm.reviewCount;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🔥 0 streak', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w700)),
              Text('💎 0', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Elephant(size: 96),
              const SizedBox(width: 8),
              Expanded(child: Text('Like memories, you will never forget it.', style: quoteStyle())),
            ],
          ),
          const SizedBox(height: 14),
          VaciCard(
            color: VaciColors.soft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('REVIEW TIME', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                Text('$due', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800)),
                const Text('words to review', style: TextStyle(fontWeight: FontWeight.w800)),
                Text('$due kata perlu diulang', style: const TextStyle(color: VaciColors.mute, fontSize: 12)),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Start review',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Review time arrives in Sprint 2.')),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => context.push('/add'),
            child: const VaciCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Found a new word? Keep it.', style: TextStyle(fontWeight: FontWeight.w800)),
                  Text('Tap + below, from any tab.', style: TextStyle(color: VaciColors.mute)),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => context.go('/treasury'),
            child: VaciCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${vm.all.length} words in your Treasury', style: const TextStyle(fontWeight: FontWeight.w800)),
                  const Text('View →', style: TextStyle(color: VaciColors.pri, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
