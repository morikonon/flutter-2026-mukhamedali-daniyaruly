import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

import '../../support/fakes.dart';

HttpShelfRepository repoWith(MockClientHandler handler) => HttpShelfRepository(
  ApiClient(
    MockClient(handler),
    host: 'demo.mockapi.io',
    store: FakeStore()..token = 'tok',
  ),
);

void main() {
  test('create POSTs JSON without id and expects 201', () async {
    late http.Request sent;
    final repo = repoWith((req) async {
      sent = req;
      return http.Response(jsonEncode(shelfJson), 201);
    });
    final draft = ShelfEntry.fromJson(shelfJson).copyWith(id: '');
    final saved = await repo.create(draft);
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/shelf');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect((jsonDecode(sent.body) as Map).containsKey('id'), isFalse);
    expect(saved.id, '7');
  });

  test('update PUTs to /shelf/{id}', () async {
    late http.Request sent;
    final repo = repoWith((req) async {
      sent = req;
      return http.Response(jsonEncode(shelfJson), 200);
    });
    await repo.update(ShelfEntry.fromJson(shelfJson));
    expect((sent.method, sent.url.path), ('PUT', '/api/v1/shelf/7'));
  });

  test('delete accepts 204 with an empty body', () async {
    final repo = repoWith((_) async => http.Response('', 204));
    await repo.delete('7');
  });

  test('getById 404 → NotFoundException', () {
    final repo = repoWith((_) async => http.Response('"Not found"', 404));
    expect(repo.getById('99'), throwsA(isA<NotFoundException>()));
  });

  test(
    'a record with a wrong type → BadResponseException naming the field',
    () {
      final repo = repoWith(
        (_) async => http.Response(
          jsonEncode([
            {...shelfJson, 'pagesRead': 'ten'},
          ]),
          200,
        ),
      );
      expect(
        repo.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            allOf(contains('shelf'), contains('pagesRead')),
          ),
        ),
      );
    },
  );
}
