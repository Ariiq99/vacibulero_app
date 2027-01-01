import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../data/explore_content.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common.dart';
import 'package:provider/provider.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _theme = 0;
  late int _level = context.read<SettingsViewModel>().level;

  Widget _box({required bool selected, required VoidCallback onTap, required Widget child}) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? context.c.soft : context.c.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? context.c.pri : context.c.line, width: 1.5),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(18),
        children: [
          Text('Follow your curiosity.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          Text('A new word. A wider world.\nSatu kata baru, dunia yang lebih luas.',
              style: TextStyle(color: context.c.mute)),
          SizedBox(height: 16),
          Text('1 · CHOOSE A THEME', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
          SizedBox(height: 8),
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
                          Text(exploreThemes[i].emoji, style: TextStyle(fontSize: 24)),
                          Text(exploreThemes[i].name,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 18),
          Text('2 · CHOOSE YOUR LEVEL', style: TextStyle(color: context.c.mute, fontWeight: FontWeight.w800, fontSize: 12)),
          SizedBox(height: 8),
          for (var i = 0; i < levelNames.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: _box(
                selected: _level == i,
                onTap: () => setState(() => _level = i),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(levelNames[i], style: TextStyle(fontWeight: FontWeight.w800)),
                      Text(levelHints[i], style: TextStyle(color: context.c.mute, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(height: 8),
          PrimaryButton(
            label: 'Start exploring',
            onPressed: () => context.push('/explore/cards?theme=$_theme&level=$_level'),
          ),
        ],
      ),
    );
  }
}
