import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

void main() {
  test('load → first page of 10, sorted by start date', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    expect((model.count, model.hasMore, model.error), (10, true, null));
    expect(model.items.first.countryName, 'Italy');
  });

  test('load → NoConnection sets error', () async {
    final model = TripsModel(FakeTripRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
  });

  test('loadMore appends the second page and stops at the end', () async {
    final repo = FakeTripRepository();
    final model = TripsModel(repo);
    await model.load();
    await model.loadMore();
    expect((model.count, model.hasMore), (12, false));
    await model.loadMore();
    expect(repo.pageRequests, 2);
  });

  test('search waits for the pause and sends one request', () async {
    final repo = FakeTripRepository();
    final model = TripsModel(repo, debounce: const Duration(milliseconds: 10));
    model
      ..search('j')
      ..search('ja')
      ..search('jap');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((repo.pageRequests, repo.lastQuery), (1, 'jap'));
    expect(model.items.map((t) => t.countryName), ['Japan']);
  });

  test('create adds the server answer (with the server id)', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    final saved = await model.create(model.items.first.copyWith(id: ''));
    expect(saved.id, '13');
    expect(model.count, 11);
  });

  test('delete that fails on the server keeps the trip', () async {
    final repo = FakeTripRepository();
    final model = TripsModel(repo);
    await model.load();
    repo.fail = true;
    await expectLater(
      model.delete(model.items.first),
      throwsA(isA<NoConnectionException>()),
    );
    expect(model.count, 10);
  });
}
