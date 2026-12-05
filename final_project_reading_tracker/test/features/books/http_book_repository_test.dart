import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/books_page.dart';
import 'package:reading_tracker/features/books/http_book_repository.dart';

import '../../support/fakes.dart';

HttpBookRepository repoWith(MockClientHandler handler, FakeBooksCache cache) =>
    HttpBookRepository(
      ApiClient(MockClient(handler), host: 'openlibrary.org'),
      cache,
    );

void main() {
  test('search sends q/page/limit and caches the first page', () async {
    late Uri sent;
    final cache = FakeBooksCache();
    final repo = repoWith((req) async {
      sent = req.url;
      return http.Response(
        jsonEncode({
          'numFound': 1,
          'docs': [bookJson],
        }),
        200,
      );
    }, cache);
    final page = await repo.search('fox', 1);
    expect(sent.path, '/search.json');
    expect(sent.queryParameters['q'], 'fox');
    expect(sent.queryParameters['page'], '1');
    expect(sent.queryParameters['limit'], '20');
    expect((page.items.length, page.fromCache), (1, false));
    expect(cache.saved?.items.single.title, 'Fantastic Mr Fox');
  });

  test('offline with a cache → saved page with fromCache', () async {
    final cache = FakeBooksCache();
    await cache.save(
      BooksPage(items: [Book.fromJson(bookJson)], total: 1, query: 'fox'),
    );
    final repo = repoWith((_) => throw const SocketException('down'), cache);
    final page = await repo.search('anything', 1);
    expect(page.fromCache, isTrue);
    expect(page.items.single.key, '/works/OL45804W');
  });

  test('offline without a cache → NoConnectionException', () {
    final repo = repoWith(
      (_) => throw const SocketException('down'),
      FakeBooksCache(),
    );
    expect(repo.search('fox', 1), throwsA(isA<NoConnectionException>()));
  });

  test(
    'wrong type in a doc → BadResponseException with resource and field',
    () {
      final repo = repoWith(
        (_) async => http.Response(
          jsonEncode({
            'numFound': 1,
            'docs': [
              {...bookJson, 'title': 42},
            ],
          }),
          200,
        ),
        FakeBooksCache(),
      );
      expect(
        repo.search('fox', 1),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            allOf(contains('books'), contains("'title'")),
          ),
        ),
      );
    },
  );
}
