import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  Widget _badge(BuildContext context, String icon, String name, String detail, bool earned, {double? progress}) {
    return VaciCard(
      child: Row(
        children: [
          Text(earned ? icon : '🔒', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(detail, style: TextStyle(color: context.c.mute, fontSize: 12)),
                if (progress != null && !earned) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: context.c.line,
                      color: context.c.pri,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final vm = context.watch<WordsViewModel>();
    final pr = context.watch<ProgressViewModel>();
    final theme = context.watch<ThemeViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final mastered = vm.count((w) => w.status == WordStatus.mastered);
    final stage = ProgressViewModel.stageFor(pr.growthPoints(mastered));
    final week = pr.weekActivity();
    const dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final weekly = pr.weeklyCount;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Your progress', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          Text(auth.displayName ?? auth.email ?? 'Guest', style: TextStyle(color: context.c.mute)),
          if (auth.displayName != null && auth.email != null)
            Text(auth.email!, style: TextStyle(color: context.c.mute, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: [
              Elephant(size: 84, stage: stage),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🔥 ${pr.streak} day streak', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text('💎 ${pr.gems} gems', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text('${ProgressViewModel.stageNames[stage - 1]} elephant', style: TextStyle(color: context.c.mute)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: VaciCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('$mastered', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                    Text('words mastered\nof ${vm.all.length} saved', style: TextStyle(color: context.c.mute, fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VaciCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${pr.retention}%', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                    Text('retention\nacross reviews', style: TextStyle(color: context.c.mute, fontSize: 12)),
                  ]),
                ),
              ),
            ],
          ),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Weekly goal', style: TextStyle(fontWeight: FontWeight.w800)),
                    Text('$weekly / ${ProgressViewModel.weeklyGoal}', style: TextStyle(color: context.c.mute)),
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
              ],
            ),
          ),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Learning activity', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(right: i < 6 ? 6 : 0),
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: week[i] ? context.c.pri : context.c.line,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(week[i] ? '✓' : dayNames[i],
                              style: TextStyle(color: week[i] ? context.c.onPri : context.c.mute, fontSize: 12)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${week.where((d) => d).length} of 7 days this week. Small steps, every day.',
                    style: TextStyle(color: context.c.mute, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Text('Badges', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          _badge(context, '🏅', '7 Day Streak', pr.streak >= 7 ? 'Earned. Beautiful consistency!' : '${pr.streak} / 7 days',
              pr.streak >= 7, progress: pr.streak / 7),
          _badge(context, '🧭', 'Context Explorer', 'Finish a context review', pr.answers > 0),
          _badge(context, '👑', '50 Words Master', '$mastered / 50 words mastered', mastered >= 50,
              progress: mastered / 50),
          const SizedBox(height: 4),
          const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {theme.mode},
                    onSelectionChanged: (s) => theme.setMode(s.first),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Guide language', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Indonesia')),
                      ButtonSegment(value: false, label: Text('English')),
                    ],
                    selected: {settings.guideId},
                    onSelectionChanged: (s) => settings.setGuideId(s.first),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Sound', style: TextStyle(fontWeight: FontWeight.w800)),
                    Row(
                      children: [
                        Text(settings.soundOn ? 'On' : 'Off', style: TextStyle(color: context.c.mute)),
                        Switch(value: settings.soundOn, onChanged: settings.setSound),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          PrimaryButton(
            label: 'Reset demo data',
            ghost: true,
            onPressed: () async {
              final words = context.read<WordsViewModel>();
              final progress = context.read<ProgressViewModel>();
              final ok = await _confirm(context, 'Reset demo data?',
                  'This restores the sample words and clears streak, gems and progress for this account.', 'Reset');
              if (ok) {
                await words.resetDemo();
                await progress.reset();
              }
            },
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Log out',
            ghost: true,
            onPressed: () async {
              final authVm = context.read<AuthViewModel>();
              final ok = await _confirm(context, 'Log out?', 'Your words stay saved in your account.', 'Log out');
              if (ok) await authVm.signOut();
            },
          ),
        ],
      ),
    );
  }
}
