import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/auth/auth_model.dart';

import '../../core/storage/fake_secure_store.dart';

void main() {
  test('login saves the token in secure storage', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store, delay: Duration.zero);
    expect(await auth.login('a@b.kz', 'password1'), isNull);
    expect((auth.signedIn, store.token != null), (true, true));
  });

  test('server rejects → error message, no token', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store, delay: Duration.zero);
    expect(await auth.login('a@b.kz', 'wrongpass'), isNotNull);
    expect((auth.signedIn, store.token), (false, null));
  });

  test('logout deletes the token', () async {
    final store = FakeSecureStore('tok');
    final auth = AuthModel(store, token: 'tok');
    await auth.logout();
    expect((auth.signedIn, store.token), (false, null));
  });
}
