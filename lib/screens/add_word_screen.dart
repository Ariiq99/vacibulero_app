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
import '../widgets/new_word_sheet.dart';

class AddWordScreen extends StatefulWidget {
  final String? prefill;
  const AddWordScreen({super.key, this.prefill});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.prefill ?? '');
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit() async {
    final vm = context.read<WordsViewModel>();
    setState(() => _loading = true);
    final result = await vm.addWord(_controller.text);
    if (!mounted) return;
    setState(() => _loading = false);
    switch (result.outcome) {
      case AddOutcome.empty:
        _snack('Type a word first.');
      case AddOutcome.duplicate:
        _snack('Already in your Treasury.');
      case AddOutcome.added:
        context.read<ProgressViewModel>().onWordSaved();
        SoundService.success();
        _showSheet(result.entry!);
    }
  }

  void _showSheet(WordEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.c.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => NewWordSheet(
        entry: entry,
        onAnother: () {
          Navigator.of(sheetContext).pop();
          _controller.clear();
        },
        onTreasury: () {
          Navigator.of(sheetContext).pop();
          context.go('/treasury');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Elephant(size: 100),
              SizedBox(height: 8),
              Text('Found a new word?', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text(
                'Type it below. We’ll do the rest.\nKetik katanya, sisanya kami yang urus.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.c.mute),
              ),
              SizedBox(height: 18),
              TextField(
                controller: _controller,
                autofocus: true,
                textAlign: TextAlign.center,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  hintText: 'e.g. serendipity',
                  filled: true,
                  fillColor: context.c.card,
                  contentPadding: EdgeInsets.all(18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: context.c.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: context.c.pri, width: 1.5),
                  ),
                ),
              ),
              SizedBox(height: 14),
              PrimaryButton(label: _loading ? 'Looking it up…' : 'Add word', onPressed: _loading ? null : _submit),
              SizedBox(height: 10),
              Text('Try: wanderlust · ephemeral', style: TextStyle(color: context.c.mute, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
