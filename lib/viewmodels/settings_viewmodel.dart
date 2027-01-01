import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/sound_service.dart';

/// Device settings: onboarding, guide language, level and sound.
class SettingsViewModel extends ChangeNotifier {
  bool onboardingDone = false;
  bool guideId = true; // true = Bahasa Indonesia, false = English
  int level = 0; // 0 Beginner, 1 Intermediate, 2 Advanced
  bool soundOn = true;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    onboardingDone = p.getBool('vaci_onboarding_done') ?? false;
    guideId = p.getBool('vaci_guide_id') ?? true;
    level = p.getInt('vaci_level') ?? 0;
    soundOn = p.getBool('vaci_sound') ?? true;
    SoundService.enabled = soundOn;
  }

  Future<void> completeOnboarding({required bool guideId, required int level}) async {
    this.guideId = guideId;
    this.level = level;
    onboardingDone = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool('vaci_onboarding_done', true);
    await p.setBool('vaci_guide_id', guideId);
    await p.setInt('vaci_level', level);
    notifyListeners();
  }

  Future<void> setGuideId(bool v) async {
    guideId = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('vaci_guide_id', v);
  }

  Future<void> setSound(bool v) async {
    soundOn = v;
    SoundService.enabled = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('vaci_sound', v);
  }
}
