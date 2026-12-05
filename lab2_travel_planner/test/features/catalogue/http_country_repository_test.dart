import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/http_country_repository.dart';

import '../../core/storage/fake_secure_store.dart';
import 'country_fixture.dart';
import 'fake_countries_cache.dart';

HttpCountryRepository repoWith(
  MockClientHandler handler, [
  FakeCountriesCache? cache,
]) => HttpCountryRepository(
  ApiClient(MockClient(handler), host: 'test.host', store: FakeSecureStore()),
  cache ?? FakeCountriesCache(),
);

void main() {
  test('search uses the API query /name/{q} with fields', () async {
    late Uri url;
    final cache = FakeCountriesCache();
    final repo = repoWith((req) async {
      url = req.url;
      return http.Response.bytes(utf8.encode(jsonEncode([countryJson])), 200);
    }, cache);
    final r = await repo.search(query: 'kaz');
    expect(url.path, '/v3.1/name/kaz');
    expect(url.queryParameters['fields'], contains('maps'));
    expect((r.items.length, r.fromCache, cache.saved?.length), (1, false, 1));
  });

  test('no query, no region → /all (fields is required there)', () async {
    late Uri url;
    final repo = repoWith((req) async {
      url = req.url;
      return http.Response('[]', 200);
    });
    await repo.search();
    expect(url.path, '/v3.1/all');
    expect((url.queryParameters['fields'] ?? '').split(','), hasLength(10));
  });

  test('404 on search = nothing found → empty list', () async {
    final repo = repoWith((_) async => http.Response('{"status":404}', 404));
    final r = await repo.search(query: 'zzz');
    expect(r.items, isEmpty);
  });

  test('offline with cache → saved list, fromCache = true', () async {
    final cache = FakeCountriesCache()..saved = [Country.fromJson(countryJson)];
    final repo = repoWith((_) => throw const SocketException('down'), cache);
    final r = await repo.search();
    expect((r.items.length, r.fromCache), (1, true));
  });

  test('offline without cache → NoConnectionException', () {
    final repo = repoWith((_) => throw const SocketException('down'));
    expect(repo.search(), throwsA(isA<NoConnectionException>()));
  });

  test('wrong type → BadResponseException with resource and field', () {
    final bad = {...countryJson, 'population': 'many'};
    final repo = repoWith(
      (_) async => http.Response.bytes(utf8.encode(jsonEncode([bad])), 200),
    );
    expect(
      repo.search(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('countries'), contains('population')),
        ),
      ),
    );
  });
}
