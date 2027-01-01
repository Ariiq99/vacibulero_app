import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vacibulero/models/study_word.dart';
import 'package:vacibulero/models/word_entry.dart';
import 'package:vacibulero/viewmodels/progress_viewmodel.dart';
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

  group('Sentence variation (PB-17)', () {
    test('first review uses a variant, not the original sentence', () async {
      final vm = await freshVm();
      final entry = vm.byWord('resilient')!;
      final q = vm.studyForReview(entry);
      expect(q.sentenceIndex, 1);
      expect(q.example, isNot(entry.example));
      expect(q.example.toLowerCase(), contains('resilient'));
    });

    test('each review shows a new sentence until all are used', () async {
      final vm = await freshVm();
      final seen = <String>{vm.byWord('resilient')!.example};
      for (var i = 0; i < 3; i++) {
        final entry = vm.byWord('resilient')!;
        final q = vm.studyForReview(entry);
        expect(seen.contains(q.example), isFalse);
        seen.add(q.example);
        await vm.recordReview(
          'resilient',
          false,
          sentenceIndex: q.sentenceIndex,
        );
      }
      expect(seen.length, 4);
    });

    test('after all sentences are used it reuses the oldest one', () async {
      final vm = await freshVm();
      for (var i = 1; i <= 3; i++) {
        await vm.recordReview('resilient', false, sentenceIndex: i);
      }
      expect(nextSentenceIndex(vm.byWord('resilient')!), 1);
    });
  });

  group('Progress: streak, gems, weekly goal', () {
    final mon = DateTime(2026, 12, 21, 9);
    final tue = DateTime(2026, 12, 22, 9);
    final thu = DateTime(2026, 12, 24, 9);

    Future<ProgressViewModel> freshProgress() async {
      SharedPreferences.setMockInitialValues({});
      final pr = ProgressViewModel();
      await pr.load();
      return pr;
    }

    test('completing a review gives gems and starts a streak', () async {
      final pr = await freshProgress();
      final r = await pr.completeReview(now: mon);
      expect(r.gems, 15);
      expect(r.streak, 1);
      expect(pr.gems, 15);
    });

    test('a second review on the same day adds gems but not streak', () async {
      final pr = await freshProgress();
      await pr.completeReview(now: mon);
      final r = await pr.completeReview(now: mon);
      expect(r.streakIncreased, isFalse);
      expect(pr.streakAt(mon), 1);
      expect(pr.gems, 30);
    });

    test('consecutive days extend the streak, a gap resets it', () async {
      final pr = await freshProgress();
      await pr.completeReview(now: mon);
      await pr.completeReview(now: tue);
      expect(pr.streakAt(tue), 2);
      expect(pr.streakAt(thu), 0);
      final r = await pr.completeReview(now: thu);
      expect(r.streak, 1);
    });

    test(
      'weekly goal counts saved words and correct answers, then resets',
      () async {
        final pr = await freshProgress();
        await pr.onWordSaved(now: mon);
        await pr.onWordSaved(now: mon);
        await pr.onAnswer(true, now: mon);
        await pr.onAnswer(false, now: mon);
        expect(pr.weeklyAt(mon), 3);
        expect(pr.weeklyAt(DateTime(2026, 12, 28)), 0);
      },
    );

    test('retention is correct answers over all answers', () async {
      final pr = await freshProgress();
      await pr.onAnswer(true, now: mon);
      await pr.onAnswer(true, now: mon);
      await pr.onAnswer(false, now: mon);
      expect(pr.retention, 67);
    });

    test('week activity marks the days with a completed review', () async {
      final pr = await freshProgress();
      await pr.completeReview(now: tue);
      final week = pr.weekActivity(now: tue);
      expect(week, [false, true, false, false, false, false, false]);
    });

    test('mascot stages follow growth points', () {
      expect(ProgressViewModel.stageFor(0), 1);
      expect(ProgressViewModel.stageFor(9), 1);
      expect(ProgressViewModel.stageFor(10), 2);
      expect(ProgressViewModel.stageFor(29), 2);
      expect(ProgressViewModel.stageFor(30), 3);
      expect(ProgressViewModel.stageFor(60), 4);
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
