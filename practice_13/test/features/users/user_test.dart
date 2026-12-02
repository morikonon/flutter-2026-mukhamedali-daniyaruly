import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13/features/users/user.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  test('fromJson parses the real user 1', () {
    final u = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
    expect(u.name, 'Leanne Graham');
    expect(u.address.city, 'Gwenborough');
    expect(u.address.geo.lat, -37.3159);
  });

  test('fromJson with "id" as a String throws TypeError', () {
    final json = user1Json.replaceFirst('"id":1', '"id":"1"');
    expect(
      () => User.fromJson(jsonDecode(json) as Map<String, dynamic>),
      throwsA(isA<TypeError>()),
    );
  });

  test('planted bug: lat as a number throws TypeError in Geo.fromJson', () {
    final json = {'lat': -37.3159, 'lng': '81.1496'};
    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
