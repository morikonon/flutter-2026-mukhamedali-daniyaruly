import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/features/users/user.dart';
import 'package:users/features/users/user_repository.dart';

import '../../fakes/fakes.dart';

HttpUserRepository repoWith(
  MockClientHandler handler, {
  FakeStore? store,
  FakeCache? cache,
}) => HttpUserRepository(
  ApiClient(
    store ?? FakeStore(),
    host: 'test.host',
    client: MockClient(handler),
  ),
  cache ?? FakeCache(),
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

  test('SocketException and no cache → NoConnectionException', () {
    final repo = repoWith((_) => throw const SocketException('down'));
    expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('offline with cache → saved data, fromCache = true', () async {
    final cache = FakeCache()..saved = [User.fromJson(userJson)];
    final repo = repoWith(
      (_) => throw const SocketException('down'),
      cache: cache,
    );
    final r = await repo.getAll();
    expect((r.items.length, r.fromCache), (1, true));
  });

  test('online → host from Env, Bearer token, saved to cache', () async {
    late http.Request sent;
    final cache = FakeCache();
    final repo = repoWith(
      (req) async {
        sent = req;
        return http.Response(jsonEncode([userJson]), 200);
      },
      store: FakeStore()..token = 'tok_1',
      cache: cache,
    );
    final r = await repo.getAll();
    expect(r.fromCache, isFalse);
    expect(sent.url.host, 'test.host');
    expect(sent.headers['Authorization'], 'Bearer tok_1');
    expect(cache.saved, hasLength(1));
  });

  test('wrong JSON type → BadResponseException, not a crash', () {
    final bad = {...userJson, 'id': '1'};
    final repo = repoWith((_) async => http.Response(jsonEncode([bad]), 200));
    expect(repo.getAll(), throwsA(isA<BadResponseException>()));
  });
}
