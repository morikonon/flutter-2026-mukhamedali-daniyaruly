import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

const fakeUsersJson = [
  {
    'id': 1,
    'name': 'Aigerim Sadykova',
    'email': 'aigerim@demo.kz',
    'address': {
      'city': 'Almaty',
      'geo': {'lat': '43.2380', 'lng': '76.9453'},
    },
  },
  {
    'id': 2,
    'name': 'Timur Bekov',
    'email': 'timur@demo.kz',
    'address': {
      'city': 'Astana',
      'geo': {'lat': '51.1694', 'lng': '71.4491'},
    },
  },
];

class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.json = fakeUsersJson,
  });

  final bool fail;
  final Duration delay;
  final List<Map<String, dynamic>> json;

  Future<List<User>> _users() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    return [for (final j in json) User.fromJson(j)];
  }

  @override
  Future<UsersResult> getAll() async =>
      (items: await _users(), fromCache: false);

  @override
  Future<User> getById(int id) async => (await _users()).firstWhere(
    (u) => u.id == id,
    orElse: () => throw const NotFoundException(),
  );

  @override
  Future<User> create(User draft) async {
    await _users();
    return draft;
  }
}
