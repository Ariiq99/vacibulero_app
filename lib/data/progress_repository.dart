import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local storage of streak, gems, weekly goal and activity, per account.
class ProgressRepository {
  final String userKey;
  ProgressRepository({this.userKey = 'guest'});

  String get _key => 'vaci_progress_v1_$userKey';

  Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> save(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data));
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
