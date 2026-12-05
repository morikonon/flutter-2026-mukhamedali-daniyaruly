import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

// Фейковая авторизация: «сервер» пускает только почту @kbtu.kz.
// Токен пишется в SecureStore, а ApiClient сам добавит его в заголовок.
class AuthModel extends ChangeNotifier {
  AuthModel(
    this._store, {
    this._token,
    this.delay = const Duration(milliseconds: 800),
  });

  final SecureStore _store;
  final Duration delay;
  String? _token;

  bool get signedIn => _token != null;

  // null — вход удался; строка — ошибка «сервера» для экрана.
  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (!email.trim().toLowerCase().endsWith('@kbtu.kz')) {
      return 'Only KBTU accounts can sign in (name@kbtu.kz)';
    }
    final token = 'tok_${email.hashCode.abs()}';
    await _store.saveToken(token);
    _token = token;
    notifyListeners();
    return null;
  }

  // И кнопка «Sign out», и 401 от сервера приходят сюда.
  Future<void> signOut() async {
    await _store.clear();
    if (_token == null) return;
    _token = null;
    notifyListeners();
  }
}
