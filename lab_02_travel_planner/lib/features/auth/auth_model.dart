import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

// Фейковый вход: токен генерируется локально, но живёт там же, где жил бы настоящий.
class AuthModel extends ChangeNotifier {
  AuthModel(
    this._store, {
    this._token,
    this.delay = const Duration(seconds: 1),
  });

  final SecureStore _store;
  final Duration delay;
  String? _token;

  bool get signedIn => _token != null;

  // null — успех, строка — сообщение "от сервера" для экрана
  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (password == 'wrongpass') return 'Wrong email or password';
    final token = 'tok_${email.hashCode}';
    await _store.saveToken(token);
    _token = token;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
