import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

import '../../support/fakes.dart';

ApiClient clientWith(
  MockClientHandler handler, {
  FakeStore? store,
  void Function()? onUnauthorized,
}) => ApiClient(
  MockClient(handler),
  host: 'test.host',
  store: store,
  onUnauthorized: onUnauthorized,
);

void main() {
  test('404 → NotFoundException', () {
    final api = clientWith((_) async => http.Response('{}', 404));
    expect(api.getJson('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 → ServerException with the status', () {
    final api = clientWith((_) async => http.Response('', 500));
    expect(
      api.getJson('/x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException → NoConnectionException', () {
    final api = clientWith((_) => throw const SocketException('down'));
    expect(api.getJson('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('401 → UnauthorizedException and the sign-out callback', () async {
    var signedOut = false;
    final api = clientWith(
      (_) async => http.Response('', 401),
      onUnauthorized: () => signedOut = true,
    );
    await expectLater(api.getJson('/x'), throwsA(isA<UnauthorizedException>()));
    expect(signedOut, isTrue);
  });

  test('invalid JSON → BadResponseException', () {
    final api = clientWith((_) async => http.Response('<html>', 200));
    expect(api.getJson('/x'), throwsA(isA<BadResponseException>()));
  });

  test('POST expects 201: a 200 is a broken contract', () {
    final api = clientWith((_) async => http.Response('{}', 200));
    expect(api.postJson('/x', {}), throwsA(isA<BadResponseException>()));
  });

  test('Bearer header only when a store is given', () async {
    late http.Request sent;
    Future<http.Response> handler(http.Request r) async {
      sent = r;
      return http.Response('{}', 200);
    }

    await clientWith(handler, store: FakeStore()..token = 't1').getJson('/a');
    expect(sent.headers['Authorization'], 'Bearer t1');
    expect(sent.url.toString(), 'https://test.host/a');

    await clientWith(handler).getJson('/b');
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });
}
