import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/word_entry.dart';
import '../viewmodels/words_viewmodel.dart';
import '../widgets/common.dart';
import '../widgets/elephant.dart';
import '../widgets/word_detail_sheet.dart';

class TreasuryScreen extends StatefulWidget {
  final String? initialQuery;
  const TreasuryScreen({super.key, this.initialQuery});

  @override
  State<TreasuryScreen> createState() => _TreasuryScreenState();
}

class _TreasuryScreenState extends State<TreasuryScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuery;
    if (q != null && q.isNotEmpty) {
      _controller.text = q;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<WordsViewModel>().setQuery(q),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: context.c.pri,
      backgroundColor: context.c.card,
      labelStyle: TextStyle(
        color: selected ? context.c.onPri : context.c.ink,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      shape: StadiumBorder(
        side: BorderSide(color: selected ? context.c.pri : context.c.line),
      ),
    ),
  );

  void _openDetail(String word) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.c.bg,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => WordDetailSheet(word: word),
    );
  }

  Widget _empty(WordsViewModel vm) {
    final searching = vm.query.trim().isNotEmpty;
    return Center(
      child: VaciCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Elephant(size: 80),
            SizedBox(height: 6),
            Text(
              searching
                  ? 'No word “${vm.query.trim()}” found'
                  : 'Nothing here yet',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              'Not in your collection yet. Make it your next discovery.\nBelum ada di koleksimu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.c.mute, fontSize: 12.5),
            ),
            if (searching) ...[
              SizedBox(height: 12),
              PrimaryButton(
                label: '+ Add “${vm.query.trim()}” to Treasury',
                onPressed: () => context.push(
                  Uri(
                    path: '/add',
                    queryParameters: {'word': vm.query.trim()},
                  ).toString(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WordsViewModel>();
    final list = vm.visible;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Treasury',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            Text(
              'Your words, kept close. ${vm.all.length} saved',
              style: TextStyle(color: context.c.mute),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _controller,
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: 'Search words',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: context.c.card,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: context.c.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: context.c.pri),
                ),
              ),
            ),
            SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    'All ${vm.all.length}',
                    vm.filter == WordFilter.all,
                    () => vm.setFilter(WordFilter.all),
                  ),
                  _chip(
                    '⭐ Priority ${vm.count((w) => w.priority)}',
                    vm.filter == WordFilter.priority,
                    () => vm.setFilter(WordFilter.priority),
                  ),
                  _chip(
                    'Needs review ${vm.count((w) => w.status == WordStatus.review)}',
                    vm.filter == WordFilter.review,
                    () => vm.setFilter(WordFilter.review),
                  ),
                  _chip(
                    'Mastered ${vm.count((w) => w.status == WordStatus.mastered)}',
                    vm.filter == WordFilter.mastered,
                    () => vm.setFilter(WordFilter.mastered),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _chip(
                  'A–Z',
                  vm.sort == WordSort.az,
                  () => vm.setSort(WordSort.az),
                ),
                _chip(
                  'Newest',
                  vm.sort == WordSort.newest,
                  () => vm.setSort(WordSort.newest),
                ),
              ],
            ),
            Expanded(
              child: list.isEmpty
                  ? _empty(vm)
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: context.c.line),
                      itemBuilder: (context, i) {
                        final w = list[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () => _openDetail(w.word),
                          title: Row(
                            children: [
                              Text(
                                w.word,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                w.pos,
                                style: TextStyle(
                                  color: context.c.mute,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(w.meaningId),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (w.priority)
                                Padding(
                                  padding: EdgeInsets.only(right: 6),
                                  child: Text('⭐'),
                                ),
                              StatusChip(w.status),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
