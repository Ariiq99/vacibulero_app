import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vacibulero/models/word_entry.dart';
import 'package:vacibulero/models/study_word.dart';
import 'package:vacibulero/viewmodels/words_viewmodel.dart';

/// Unit tests for the Review time rules (PB-08) and the Treasury logic
/// (PB-03). Run with: flutter test
///
/// Seed data on first launch: adapt, reluctant, resilient, mindful (review),
/// endeavor (learning), ordinary (mastered).
Future<WordsViewModel> freshVm() async {
  SharedPreferences.setMockInitialValues({});
  final vm = WordsViewModel();
  await vm.load();
  return vm;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Review time schedule', () {
    test(
      'first correct review moves to step 1 and schedules +7 days',
      () async {
        final vm = await freshVm();
        await vm.recordReview('endeavor', true);
        final w = vm.byWord('endeavor')!;
        expect(w.step, 1);
        expect(w.status, WordStatus.learning);
        expect(
          w.dueAt!.difference(DateTime.now()).inHours,
          inInclusiveRange(167, 168),
        );
      },
    );

    test('second correct review schedules +14 days', () async {
      final vm = await freshVm();
      await vm.recordReview('endeavor', true);
      await vm.recordReview('endeavor', true);
      final w = vm.byWord('endeavor')!;
      expect(w.step, 2);
      expect(
        w.dueAt!.difference(DateTime.now()).inHours,
        inInclusiveRange(335, 336),
      );
    });

    test('three correct reviews in a row make the word mastered', () async {
      final vm = await freshVm();
      for (var i = 0; i < 3; i++) {
        await vm.recordReview('endeavor', true);
      }
      final w = vm.byWord('endeavor')!;
      expect(w.status, WordStatus.mastered);
      expect(w.step, 3);
      expect(w.dueAt, isNull);
    });

    test(
      'a wrong answer drops one step and marks the word Needs review',
      () async {
        final vm = await freshVm();
        await vm.recordReview('endeavor', true);
        await vm.recordReview('endeavor', true);
        await vm.recordReview('endeavor', false);
        final w = vm.byWord('endeavor')!;
        expect(w.step, 1);
        expect(w.status, WordStatus.review);
        expect(w.dueAt, isNull);
      },
    );

    test('a wrong answer at step 0 stays at step 0', () async {
      final vm = await freshVm();
      await vm.recordReview('resilient', false);
      final w = vm.byWord('resilient')!;
      expect(w.step, 0);
      expect(w.status, WordStatus.review);
    });
  });

  group('Due words', () {
    test('only Needs review words are due on a fresh install', () async {
      final vm = await freshVm();
      final due = vm.dueWords.map((w) => w.word).toSet();
      expect(due, {'adapt', 'reluctant', 'resilient', 'mindful'});
    });

    test('a correct review removes the word from the due list', () async {
      final vm = await freshVm();
      await vm.recordReview('adapt', true);
      expect(vm.dueWords.map((w) => w.word), isNot(contains('adapt')));
      expect(vm.dueWords.length, 3);
    });

    test('a word saved from Explore is due in 3 days, not today', () async {
      final vm = await freshVm();
      await vm.saveExploreWord(
        const StudyWord(
          word: 'grateful',
          pos: 'adjective',
          meaningId: 'bersyukur',
          example: 'I’m grateful for your help today.',
        ),
      );
      final w = vm.byWord('grateful')!;
      expect(
        w.dueAt!.difference(DateTime.now()).inHours,
        inInclusiveRange(71, 72),
      );
      expect(vm.dueWords.map((e) => e.word), isNot(contains('grateful')));
    });

    test('saving the same Explore word twice does not duplicate it', () async {
      final vm = await freshVm();
      const word = StudyWord(
        word: 'grateful',
        pos: 'adjective',
        meaningId: 'bersyukur',
      );
      await vm.saveExploreWord(word);
      await vm.saveExploreWord(word);
      expect(vm.all.where((w) => w.word == 'grateful').length, 1);
    });
  });

  group('Treasury filter, search and sort', () {
    test('search matches the word and its Indonesian meaning', () async {
      final vm = await freshVm();
      vm.setQuery('res');
      expect(vm.visible.map((w) => w.word), contains('resilient'));
      vm.setQuery('tangguh');
      expect(vm.visible.map((w) => w.word), ['resilient']);
    });

    test('priority filter shows only priority words', () async {
      final vm = await freshVm();
      vm.setFilter(WordFilter.priority);
      expect(vm.visible.map((w) => w.word).toSet(), {'reluctant', 'resilient'});
    });

    test('mastered filter shows only mastered words', () async {
      final vm = await freshVm();
      vm.setFilter(WordFilter.mastered);
      expect(vm.visible.map((w) => w.word), ['ordinary']);
    });

    test('A–Z sort puts adapt first', () async {
      final vm = await freshVm();
      vm.setSort(WordSort.az);
      expect(vm.visible.first.word, 'adapt');
    });

    test('toggling priority flips the flag', () async {
      final vm = await freshVm();
      expect(vm.byWord('adapt')!.priority, isFalse);
      await vm.togglePriority('adapt');
      expect(vm.byWord('adapt')!.priority, isTrue);
    });
  });

  group('WordEntry JSON', () {
    test('round trip keeps all fields, including a null dueAt', () {
      final original = WordEntry(
        word: 'thrive',
        pos: 'verb',
        meaningId: 'berkembang pesat',
        example: 'Plants thrive near a sunny window.',
        exampleId: 'Tanaman berkembang pesat di dekat jendela yang cerah.',
        status: WordStatus.review,
        priority: true,
        createdAt: DateTime.utc(2026, 12, 14, 8),
        step: 2,
      );
      final copy = WordEntry.fromJson(original.toJson());
      expect(copy.word, 'thrive');
      expect(copy.status, WordStatus.review);
      expect(copy.priority, isTrue);
      expect(copy.step, 2);
      expect(copy.dueAt, isNull);
      expect(copy.createdAt, original.createdAt);
    });
  });
}

///flutter run -d web-server --web-port=8080
///http://localhost:8080
