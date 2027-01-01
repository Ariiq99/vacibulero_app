import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/study_word.dart';
import '../services/sound_service.dart';
import 'common.dart';
import 'speak_button.dart';

/// Context quiz used by both Explore (quick review) and Review time.
/// Fill-in-the-blank from the word's example sentence, with an explanation
/// of why the right answer fits and why the other options do not.
class QuizPage extends StatefulWidget {
  final String title;
  final List<StudyWord> items;
  final List<StudyWord> pool;
  final bool requeueWrong;
  final void Function(StudyWord word, bool correct) onAnswered;
  final Widget Function(BuildContext context, int correct, int total) doneBuilder;

  const QuizPage({
    super.key,
    required this.title,
    required this.items,
    required this.pool,
    required this.requeueWrong,
    required this.onAnswered,
    required this.doneBuilder,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final _rng = Random();
  late final int _total = widget.items.length;
  late final List<StudyWord> _queue = List.of(widget.items);
  List<StudyWord> _options = [];
  String? _picked;
  int _correct = 0;
  int _done = 0;

  @override
  void initState() {
    super.initState();
    _buildOptions();
  }

  StudyWord get _current => _queue.first;

  RegExp get _pattern => RegExp(RegExp.escape(_current.word), caseSensitive: false);

  bool get _hasBlank => _current.example.isNotEmpty && _pattern.hasMatch(_current.example);

  void _buildOptions() {
    if (_queue.isEmpty) return;
    final others = widget.pool.where((w) => w.word != _current.word).toList()..shuffle(_rng);
    _options = [_current, ...others.take(2)]..shuffle(_rng);
    _picked = null;
  }

  void _pick(String word) {
    if (_picked != null) return;
    final ok = word == _current.word;
    setState(() {
      _picked = word;
      if (ok) _correct++;
    });
    widget.onAnswered(_current, ok);
    if (ok) {
      SoundService.success();
    } else {
      SoundService.wrong();
    }
  }

  void _next() {
    final ok = _picked == _current.word;
    setState(() {
      if (!ok && widget.requeueWrong) {
        _queue.add(_queue.removeAt(0));
      } else {
        _queue.removeAt(0);
        _done++;
      }
      _buildOptions();
    });
  }

  Widget _option(StudyWord o) {
    final picked = _picked;
    final isRight = o.word == _current.word;
    Color border = context.c.line;
    Color fill = context.c.card;
    if (picked != null) {
      if (isRight) {
        border = context.c.ok;
        fill = context.c.soft;
      } else if (o.word == picked) {
        border = context.c.bad;
      }
    }
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _pick(o.word),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Text(
            (picked != null && isRight ? '✓  ' : picked == o.word ? '✗  ' : '') + o.word,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_queue.isEmpty) return widget.doneBuilder(context, _correct, _total);
    final picked = _picked;
    final ok = picked == _current.word;
    final prompt = _hasBlank
        ? '“${_current.example.replaceFirst(_pattern, '_____')}”'
        : 'Which word means “${_current.meaningId}”?';
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.title, style: TextStyle(fontSize: 14, color: context.c.mute)),
      ),
      body: ListView(
        padding: EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _done / _total,
              minHeight: 8,
              backgroundColor: context.c.line,
              color: context.c.pri,
            ),
          ),
          SizedBox(height: 14),
          Text('Let’s use it in context.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          Text(
            _hasBlank ? 'Choose the word that completes the sentence.' : 'Choose the word that matches the meaning.',
            style: TextStyle(color: context.c.mute),
          ),
          SizedBox(height: 12),
          VaciCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('QUESTION', style: TextStyle(color: context.c.mute, fontSize: 11, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text(prompt, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.3)),
              ],
            ),
          ),
          for (final o in _options) _option(o),
          if (picked != null) ...[
            VaciCard(
              color: context.c.soft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ok
                        ? 'Nice! You got the context.'
                        : widget.requeueWrong
                            ? 'Almost! We’ll show it again.'
                            : 'Almost! It will come back in your next review.',
                    style: TextStyle(fontWeight: FontWeight.w800, color: context.c.pri),
                  ),
                  SizedBox(height: 6),
                  for (final o in _options)
                    Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: Text(
                        o.word == _current.word
                            ? '✓ ${o.word} (${o.meaningId}): ${_hasBlank ? 'completes the sentence in context.' : 'matches this meaning.'}'
                            : '✗ ${o.word} (${o.meaningId}): a different meaning, so it doesn’t fit here.',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Align(alignment: Alignment.centerLeft, child: SpeakButton(text: _current.example.isEmpty ? _current.word : _current.example)),
                  if (_current.exampleId.isNotEmpty) ...[
                    SizedBox(height: 4),
                    Text(_current.exampleId, style: TextStyle(fontSize: 12.5, color: context.c.mute)),
                  ],
                ],
              ),
            ),
            PrimaryButton(label: 'Continue', onPressed: _next),
          ],
        ],
      ),
    );
  }
}
