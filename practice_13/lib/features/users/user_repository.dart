import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final data = await _api.getJson('/users');
      if (data is! List) throw const BadResponseException('expected a list');
      final fresh = [for (final e in data) _parse(e)];
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async =>
      _parse(await _api.getJson('/users/$id'));

  @override
  Future<User> create(User draft) async =>
      _parse(await _api.postJson('/users', draft.toJson()));

  // The server broke the contract: fromJson is the right place to throw,
  // the repository is the right place to turn it into an ApiException.
  User _parse(Object? json) {
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    }
  }
}
