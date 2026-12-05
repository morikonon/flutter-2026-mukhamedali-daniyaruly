import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';

import '../../support/fakes.dart';

void main() {
  test('only a @kbtu.kz email signs in; the token goes to the store', () async {
    final store = FakeStore();
    final auth = AuthModel(store, delay: Duration.zero);
    expect(await auth.login('a@gmail.com', 'secret1'), isNotNull);
    expect(auth.signedIn, isFalse);
    expect(await auth.login('a@kbtu.kz', 'secret1'), isNull);
    expect(auth.signedIn, isTrue);
    expect(store.token, isNotNull);
  });

  test('signOut clears the stored token', () async {
    final store = FakeStore()..token = 'tok';
    final auth = AuthModel(store, token: 'tok');
    await auth.signOut();
    expect((auth.signedIn, store.token), (false, null));
  });
}
