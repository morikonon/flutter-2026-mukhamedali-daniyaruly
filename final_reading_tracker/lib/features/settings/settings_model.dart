import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shelf/reading_status.dart';

// Настройки читаются в main до runApp и приходят сюда готовыми — тема не мигает.
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    this.dark = false,
    this.onboarded = false,
    this.shelfFilter,
    this.avatarPath,
  });

  static const darkKey = 'darkMode';
  static const onboardedKey = 'onboarded';
  static const filterKey = 'shelfFilter';
  static const avatarKey = 'avatarPath';

  final SharedPreferencesAsync _prefs;
  bool dark;
  bool onboarded;
  ReadingStatus? shelfFilter;
  String? avatarPath;

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> finishOnboarding() async {
    onboarded = true;
    notifyListeners();
    await _prefs.setBool(onboardedKey, true);
  }

  Future<void> setShelfFilter(ReadingStatus? value) async {
    shelfFilter = value;
    notifyListeners();
    await _save(filterKey, value?.name);
  }

  Future<void> setAvatar(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString(avatarKey, path);
  }

  Future<void> _save(String key, String? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, value);
}
