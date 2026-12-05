import 'package:travel_planner/core/storage/secure_store.dart';

// Хранилище токена в памяти: в тестах нет Keychain/Keystore.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
