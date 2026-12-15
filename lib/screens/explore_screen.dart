import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../data/explore_content.dart';
import '../widgets/common.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _theme = 0;
  int _level = 0;

  Widget _box({required bool selected, required VoidCallback onTap, required Widget child}) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? VaciColors.soft : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? VaciColors.pri : VaciColors.line, width: 1.5),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Follow your curiosity.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const Text('A new word. A wider world.\nSatu kata baru, dunia yang lebih luas.',
              style: TextStyle(color: VaciColors.mute)),
          const SizedBox(height: 16),
          const Text('1 · CHOOSE A THEME', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < exploreThemes.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < exploreThemes.length - 1 ? 8 : 0),
                    child: _box(
                      selected: _theme == i,
                      onTap: () => setState(() => _theme = i),
                      child: Column(
                        children: [
                          Text(exploreThemes[i].emoji, style: const TextStyle(fontSize: 24)),
                          Text(exploreThemes[i].name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('2 · CHOOSE YOUR LEVEL', style: TextStyle(color: VaciColors.mute, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 8),
          for (var i = 0; i < levelNames.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _box(
                selected: _level == i,
                onTap: () => setState(() => _level = i),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(levelNames[i], style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(levelHints[i], style: const TextStyle(color: VaciColors.mute, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Start exploring',
            onPressed: () => context.push('/explore/cards?theme=$_theme&level=$_level'),
          ),
        ],
      ),
    );
  }
}
