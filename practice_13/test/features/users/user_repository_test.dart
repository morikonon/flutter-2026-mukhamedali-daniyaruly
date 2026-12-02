import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice_13/core/api/api_client.dart';
import 'package:practice_13/core/api/api_exception.dart';
import 'package:practice_13/features/users/user_repository.dart';

import '../../fakes/fake_user_repository.dart';

HttpUserRepository repoWith(MockClientHandler handler) => HttpUserRepository(
  ApiClient(FakeStore(), client: MockClient(handler)),
  FakeCache(),
);

void main() {
  test('404 → NotFoundException', () {
    final repo = repoWith((_) async => http.Response('{"error":"gone"}', 404));
    expect(repo.getById(99), throwsA(isA<NotFoundException>()));
  });

  test('500 → ServerException', () {
    final repo = repoWith((_) async => http.Response('', 500));
    expect(repo.getAll(), throwsA(isA<ServerException>()));
  });

  test('SocketException → NoConnectionException', () {
    final repo = repoWith((_) => throw const SocketException('down'));
    expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('lat as a number → BadResponseException, not a crash', () {
    final body = '[${user1Json.replaceFirst('"-37.3159"', '-37.3159')}]';
    final repo = repoWith((_) async => http.Response(body, 200));
    expect(repo.getAll(), throwsA(isA<BadResponseException>()));
  });
}
