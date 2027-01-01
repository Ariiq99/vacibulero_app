import 'package:flutter/foundation.dart';

import '../data/progress_repository.dart';
import '../services/cloud_store.dart';

class ReviewReward {
  final int gems;
  final int streak;
  final bool streakIncreased;
  const ReviewReward({required this.gems, required this.streak, required this.streakIncreased});
}

/// Streak, gems, weekly goal, activity and mascot growth.
class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel({CloudStore? cloud}) : _cloud = cloud;

  final CloudStore? _cloud;
  ProgressRepository _repo = ProgressRepository();
  String? _boundUser;
  bool _hasBound = false;

  static const weeklyGoal = 20;
  static const gemsPerReview = 15;
  static const thresholds = [0, 10, 30, 60];
  static const stageNames = ['Seedling', 'Little', 'Growing', 'Mighty'];

  int _streak = 0;
  String? _lastActive;
  int gems = 0;
  int _weekly = 0;
  String? _weekStart;
  int answers = 0;
  int correct = 0;
  List<String> _days = [];

  // ----- date helpers -----
  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime weekStartOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

  static DateTime _yesterday(DateTime d) => DateTime(d.year, d.month, d.day - 1);

  // ----- derived values -----
  int streakAt(DateTime now) {
    if (_lastActive == null) return 0;
    final ok = _lastActive == dayKey(now) || _lastActive == dayKey(_yesterday(now));
    return ok ? _streak : 0;
  }

  int get streak => streakAt(DateTime.now());

  int weeklyAt(DateTime now) => _weekStart == dayKey(weekStartOf(now)) ? _weekly : 0;

  int get weeklyCount => weeklyAt(DateTime.now());

  int get retention => answers == 0 ? 0 : (correct * 100 / answers).round();

  /// Mon..Sun flags for the current week.
  List<bool> weekActivity({DateTime? now}) {
    final start = weekStartOf(now ?? DateTime.now());
    return List.generate(7, (i) => _days.contains(dayKey(DateTime(start.year, start.month, start.day + i))));
  }

  int growthPoints(int mastered) => mastered + streak;

  static int stageFor(int points) {
    var stage = 1;
    for (var i = 0; i < thresholds.length; i++) {
      if (points >= thresholds[i]) stage = i + 1;
    }
    return stage;
  }

  /// Points needed for the next stage, or null at the last stage.
  static int? nextThreshold(int stage) => stage >= thresholds.length ? null : thresholds[stage];

  // ----- account binding and storage -----
  void bindUser(String? userId) {
    if (_hasBound && _boundUser == userId) return;
    _hasBound = true;
    _boundUser = userId;
    _repo = ProgressRepository(userKey: userId ?? 'guest');
    _apply({});
    load();
  }

  void _apply(Map<String, dynamic> m) {
    _streak = (m['streak'] ?? 0) as int;
    _lastActive = m['lastActive'] as String?;
    gems = (m['gems'] ?? 0) as int;
    _weekly = (m['weekly'] ?? 0) as int;
    _weekStart = m['weekStart'] as String?;
    answers = (m['answers'] ?? 0) as int;
    correct = (m['correct'] ?? 0) as int;
    _days = ((m['days'] ?? []) as List<dynamic>).map((e) => e as String).toList();
  }

  Map<String, dynamic> toJson() => {
        'streak': _streak,
        'lastActive': _lastActive,
        'gems': gems,
        'weekly': _weekly,
        'weekStart': _weekStart,
        'answers': answers,
        'correct': correct,
        'days': _days,
      };

  Future<void> load() async {
    final bound = _boundUser;
    _apply(await _repo.load());
    notifyListeners();
    final cloud = _cloud;
    if (cloud == null || bound == null) return;
    final row = await cloud.fetch(bound);
    if (bound != _boundUser) return;
    final remote = row?['progress'];
    if (remote is Map) {
      _apply(Map<String, dynamic>.from(remote));
      await _repo.save(toJson());
      notifyListeners();
    } else {
      await cloud.push(bound, {'progress': toJson()});
    }
  }

  Future<void> _persist() async {
    await _repo.save(toJson());
    final uid = _boundUser;
    if (uid != null) _cloud?.push(uid, {'progress': toJson()});
  }

  void _rollWeek(DateTime now) {
    final current = dayKey(weekStartOf(now));
    if (_weekStart != current) {
      _weekStart = current;
      _weekly = 0;
    }
  }

  // ----- events -----
  Future<void> onWordSaved({DateTime? now}) async {
    final n = now ?? DateTime.now();
    _rollWeek(n);
    _weekly++;
    await _persist();
    notifyListeners();
  }

  Future<void> onAnswer(bool ok, {DateTime? now}) async {
    final n = now ?? DateTime.now();
    _rollWeek(n);
    answers++;
    if (ok) {
      correct++;
      _weekly++;
    }
    await _persist();
    notifyListeners();
  }

  /// Called once when a Review time session is finished.
  Future<ReviewReward> completeReview({DateTime? now}) async {
    final n = now ?? DateTime.now();
    final today = dayKey(n);
    var increased = false;
    if (_lastActive != today) {
      _streak = _lastActive == dayKey(_yesterday(n)) ? _streak + 1 : 1;
      _lastActive = today;
      increased = true;
    }
    if (!_days.contains(today)) _days.add(today);
    if (_days.length > 30) _days = _days.sublist(_days.length - 30);
    gems += gemsPerReview;
    await _persist();
    notifyListeners();
    return ReviewReward(gems: gemsPerReview, streak: _streak, streakIncreased: increased);
  }

  Future<void> reset() async {
    await _repo.reset();
    _apply({});
    await _persist();
    notifyListeners();
  }
}
