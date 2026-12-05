import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/expenses/expense.dart';
import 'package:travel_planner/features/expenses/http_expense_repository.dart';

import '../../core/storage/fake_secure_store.dart';
import 'expense_fixture.dart';

HttpExpenseRepository repoWith(MockClientHandler handler) =>
    HttpExpenseRepository(
      ApiClient(
        MockClient(handler),
        host: 'test.host',
        store: FakeSecureStore(),
      ),
    );

void main() {
  test('getForTrip filters by tripId on the server', () async {
    late Uri url;
    final repo = repoWith((req) async {
      url = req.url;
      return http.Response(jsonEncode([expenseJson]), 200);
    });
    final items = await repo.getForTrip('7');
    expect(
      (url.path, url.queryParameters['tripId']),
      ('/api/v1/expenses', '7'),
    );
    expect(items.single.title, 'Sushi');
  });

  test('404 for a trip without expenses → empty list', () async {
    final repo = repoWith((_) async => http.Response('"Not found"', 404));
    expect(await repo.getForTrip('99'), isEmpty);
  });

  test('create → POST without id', () async {
    late http.Request sent;
    final repo = repoWith((req) async {
      sent = req;
      return http.Response(jsonEncode(expenseJson), 201);
    });
    await repo.create(Expense.fromJson(expenseJson).copyWith(id: ''));
    expect(sent.method, 'POST');
    expect(jsonDecode(sent.body), isNot(contains('id')));
  });

  test('unknown category → BadResponseException', () {
    final bad = {...expenseJson, 'category': 'casino'};
    final repo = repoWith((_) async => http.Response(jsonEncode([bad]), 200));
    expect(repo.getForTrip('7'), throwsA(isA<BadResponseException>()));
  });
}
