import 'package:users/core/storage/secure_store.dart';
import 'package:users/features/users/user.dart';
import 'package:users/features/users/users_cache.dart';

class FakeStore implements SecureStore {
  String? token;
  @override
  Future<void> saveToken(String t) async => token = t;
  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> clear() async => token = null;
}

class FakeCache implements UsersCache {
  List<User>? saved;
  @override
  Future<void> save(List<User> list) async => saved = list;
  @override
  Future<List<User>?> load() async => saved;
}

const userJson = {
  'id': 1,
  'name': 'Leanne Graham',
  'email': 'Sincere@april.biz',
  'phone': '1-770-736-8031 x56442',
  'website': 'hildegard.org',
  'address': {'city': 'Gwenborough'},
};
