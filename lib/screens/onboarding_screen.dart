import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;
  bool _guideId = true;
  int _level = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _finish() => context.read<SettingsViewModel>().completeOnboarding(guideId: _guideId, level: _level);

  Widget _choice(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? context.c.soft : context.c.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? context.c.pri : context.c.line, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
                if (selected) Icon(Icons.check_circle, color: context.c.pri),
              ],
            ),
          ),
        ),
      );

  Widget _setupPage() {
    const levels = ['Beginner', 'Intermediate', 'Advanced'];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Center(child: Elephant(size: 96)),
        const SizedBox(height: 8),
        const Text('Welcome! Selamat datang!',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Let’s set up your guide. Kita atur dulu panduanmu.',
            textAlign: TextAlign.center, style: TextStyle(color: context.c.mute)),
        const SizedBox(height: 20),
        const Text('Guide language · Bahasa panduan', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _choice('Bahasa Indonesia', _guideId, () => setState(() => _guideId = true)),
        _choice('English', !_guideId, () => setState(() => _guideId = false)),
        const SizedBox(height: 12),
        const Text('Your level · Levelmu', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < levels.length; i++)
              ChoiceChip(
                label: Text(levels[i]),
                selected: _level == i,
                onSelected: (_) => setState(() => _level = i),
                showCheckmark: false,
                selectedColor: context.c.pri,
                backgroundColor: context.c.card,
                labelStyle: TextStyle(
                  color: _level == i ? context.c.onPri : context.c.ink,
                  fontWeight: FontWeight.w700,
                ),
                shape: StadiumBorder(side: BorderSide(color: _level == i ? context.c.pri : context.c.line)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _guideId
              ? 'Beginner: penjelasan dan petunjuk lebih banyak dalam Bahasa Indonesia. Bisa diubah di Profile.'
              : 'You can change the guide language any time in Profile.',
          style: TextStyle(color: context.c.mute, fontSize: 12),
        ),
      ],
    );
  }

  Widget _howPage() {
    final steps = _guideId
        ? const [
            ('✍️', 'Capture', 'Nemu kata baru? Ketuk + dan ketik. Arti, pelafalan, dan contoh kalimat kami yang isi.'),
            ('🧭', 'Explore', 'Pilih tema dan level, balik kartu, lalu uji ingatanmu.'),
            ('🔁', 'Review time', 'Mengulang kata yang hampir terlupa, hanya beberapa menit sehari. Kata yang sudah kamu kuasai istirahat dulu.'),
            ('🐘', 'Tumbuh bersama', 'Gajah kecilmu tumbuh seiring kamu belajar.'),
          ]
        : const [
            ('✍️', 'Capture', 'Found a new word? Tap + and type it. We fill in the meaning, pronunciation and examples.'),
            ('🧭', 'Explore', 'Pick a theme and level, flip the cards, then check your memory.'),
            ('🔁', 'Review time', 'A short daily practice of the words you’re about to forget. Words you know well rest for a while.'),
            ('🐘', 'Grow together', 'Your little elephant grows as you learn.'),
          ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(_guideId ? 'Cara kerjanya' : 'How it works',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (final s in steps)
          VaciCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.$1, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(s.$3, style: TextStyle(color: context.c.mute)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: Text('Skip', style: TextStyle(color: context.c.mute))),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                onPageChanged: (i) => setState(() => _index = i),
                children: [_setupPage(), _howPage()],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 2; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: _index == i ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _index == i ? context.c.pri : context.c.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: PrimaryButton(
                label: _index == 0 ? 'Continue · Lanjut' : 'Start learning · Mulai belajar',
                onPressed: _index == 0
                    ? () => _page.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut)
                    : _finish,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
