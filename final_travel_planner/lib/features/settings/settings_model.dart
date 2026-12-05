import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Настройки читаются в main() до runApp, поэтому сюда приходят уже готовые значения —
// тема не мигает при запуске.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this.dark, this.region, this.photoPath});

  final SharedPreferencesAsync _prefs;
  bool dark;
  String? region;
  String? photoPath;

  static const darkKey = 'darkMode';
  static const regionKey = 'region';
  static const photoKey = 'photoPath';
  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> setRegion(String? value) async {
    region = value;
    notifyListeners();
    await _save(regionKey, value);
  }

  Future<void> setPhoto(String path) async {
    photoPath = path;
    notifyListeners();
    await _prefs.setString(photoKey, path);
  }

  Future<void> _save(String key, String? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, value);
}
