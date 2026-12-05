import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/http_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

import '../../core/storage/fake_secure_store.dart';
import 'trip_fixture.dart';

HttpTripRepository repoWith(MockClientHandler handler) => HttpTripRepository(
  ApiClient(MockClient(handler), host: 'test.host', store: FakeSecureStore()),
);

void main() {
  test('create → POST without id, JSON body, 201 → saved trip', () async {
    late http.Request sent;
    final repo = repoWith((req) async {
      sent = req;
      return http.Response(jsonEncode(tripJson), 201);
    });
    final draft = Trip.fromJson(tripJson).copyWith(id: '');
    final saved = await repo.create(draft);
    expect((sent.method, sent.url.path), ('POST', '/api/v1/trips'));
    expect(jsonDecode(sent.body), isNot(contains('id')));
    expect(saved.id, '7');
  });

  test('update → PUT /trips/{id}', () async {
    late http.Request sent;
    final repo = repoWith((req) async {
      sent = req;
      return http.Response(jsonEncode(tripJson), 200);
    });
    await repo.update(Trip.fromJson(tripJson));
    expect((sent.method, sent.url.path), ('PUT', '/api/v1/trips/7'));
  });

  test('delete accepts 204 with an empty body', () async {
    final repo = repoWith((_) async => http.Response('', 204));
    await expectLater(repo.delete('7'), completes);
  });

  test('getById 404 → NotFoundException', () {
    final repo = repoWith((_) async => http.Response('"Not found"', 404));
    expect(repo.getById('99'), throwsA(isA<NotFoundException>()));
  });

  test('wrong type → BadResponseException naming trips and the field', () {
    final bad = {...tripJson, 'budget': 'a lot'};
    final repo = repoWith((_) async => http.Response(jsonEncode([bad]), 200));
    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('trips'), contains('budget')),
        ),
      ),
    );
  });
}
