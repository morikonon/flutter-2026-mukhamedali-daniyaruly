import 'package:practice_13/core/storage/secure_store.dart';
import 'package:practice_13/features/users/user.dart';
import 'package:practice_13/features/users/users_cache.dart';

export 'package:practice_13/features/users/fake_user_repository.dart';

class FakeStore implements SecureStore {
  @override
  Future<void> saveToken(String t) async {}
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> clear() async {}
}

class FakeCache implements UsersCache {
  List<User>? saved;
  @override
  Future<void> save(List<User> list) async => saved = list;
  @override
  Future<List<User>?> load() async => saved;
}

const user1Json =
    '{"id":1,"name":"Leanne Graham","username":"Bret","email":"Sincere@april.biz",'
    '"address":{"street":"Kulas Light","suite":"Apt. 556","city":"Gwenborough",'
    '"zipcode":"92998-3874","geo":{"lat":"-37.3159","lng":"81.1496"}},'
    '"phone":"1-770-736-8031 x56442","website":"hildegard.org",'
    '"company":{"name":"Romaguera-Crona","catchPhrase":"Multi-layered client-server neural-net","bs":"harness real-time e-markets"}}';
