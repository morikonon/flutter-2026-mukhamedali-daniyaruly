import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.city,
    this.avatarPath,
    this.devHost,
  });

  final SharedPreferencesAsync _prefs;
  bool dark;
  String? city;
  String? avatarPath;
  String? devHost;

  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    city = c;
    notifyListeners();
    await _save('cityFilter', c);
  }

  Future<void> setAvatar(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }

  Future<void> setDevHost(String? host) async {
    devHost = host;
    notifyListeners();
    await _save('devHost', host);
  }

  Future<void> _save(String key, String? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, value);
}
