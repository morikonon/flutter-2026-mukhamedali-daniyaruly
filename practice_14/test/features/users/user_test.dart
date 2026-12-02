import 'package:flutter_test/flutter_test.dart';
import 'package:users/features/users/user.dart';

import '../../fakes/fakes.dart';

void main() {
  test('fromJson parses a real user', () {
    final u = User.fromJson(userJson);
    expect(u.name, 'Leanne Graham');
    expect(u.city, 'Gwenborough');
    expect(u.phoneDigits, '17707368031');
  });

  test('fromJson with "id" as a String throws TypeError', () {
    expect(
      () => User.fromJson({...userJson, 'id': '1'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('toJson → fromJson round trip keeps the data', () {
    final again = User.fromJson(User.fromJson(userJson).toJson());
    expect((again.id, again.city), (1, 'Gwenborough'));
  });
}
