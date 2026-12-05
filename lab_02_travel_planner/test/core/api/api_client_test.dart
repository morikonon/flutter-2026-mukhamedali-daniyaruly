import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';

import '../storage/fake_secure_store.dart';

ApiClient clientWith(MockClientHandler handler, {String? token}) => ApiClient(
  MockClient(handler),
  host: 'test.host',
  store: FakeSecureStore(token),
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

  test('401 → Unauthorized, 422 → ClientError', () async {
    expect(
      clientWith((_) async => http.Response('', 401)).getJson('/x'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(
      clientWith((_) async => http.Response('', 422)).getJson('/x'),
      throwsA(isA<ClientErrorException>()),
    );
  });

  test('body that is not JSON → BadResponseException', () {
    final api = clientWith((_) async => http.Response('<html>', 200));
    expect(api.getJson('/x'), throwsA(isA<BadResponseException>()));
  });

  test('POST expects 201: a 200 is a broken contract', () {
    final api = clientWith((_) async => http.Response('{}', 200));
    expect(api.postJson('/x', {}), throwsA(isA<BadResponseException>()));
  });

  test('Bearer token and Content-Type are added by ApiClient', () async {
    late http.Request sent;
    final api = clientWith((req) async {
      sent = req;
      return http.Response(jsonEncode({'ok': true}), 201);
    }, token: 'tok_1');
    await api.postJson('/x', {'a': 1});
    expect(sent.url.toString(), 'https://test.host/x');
    expect(sent.headers['Authorization'], 'Bearer tok_1');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
  });

  test('no token → no Authorization header', () async {
    late http.Request sent;
    final api = clientWith((req) async {
      sent = req;
      return http.Response('[]', 200);
    });
    await api.getJson('/x');
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });
}
