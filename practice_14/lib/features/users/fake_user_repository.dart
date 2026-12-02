import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  final _users = [
    const User(
      id: 1,
      name: 'Aigerim Sadykova',
      email: 'aigerim@demo.kz',
      city: 'Almaty',
    ),
    const User(
      id: 2,
      name: 'Timur Bekov',
      email: 'timur@demo.kz',
      city: 'Astana',
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List.of(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return _users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return draft;
  }
}
