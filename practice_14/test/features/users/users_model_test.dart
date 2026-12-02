import 'package:flutter_test/flutter_test.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/features/users/fake_user_repository.dart';
import 'package:users/features/users/users_model.dart';

void main() {
  test('load → items from the repository', () async {
    final model = UsersModel(FakeUserRepository());
    await model.load();
    expect((model.items.length, model.loading, model.error), (2, false, null));
  });

  test('load → NoConnection sets error', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
