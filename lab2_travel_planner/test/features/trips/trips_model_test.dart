import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

void main() {
  test('load → trips from the repository', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    expect((model.count, model.loading, model.error), (2, false, null));
  });

  test('load → NoConnection sets error', () async {
    final model = TripsModel(FakeTripRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
  });

  test('byStartDate sorts a copy, server order stays', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    expect(model.byStartDate.map((t) => t.id), ['2', '1']);
    expect(model.items.map((t) => t.id), ['1', '2']);
  });

  test('create adds the server answer (with the server id)', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    final saved = await model.create(model.items.first.copyWith(id: ''));
    expect(saved.id, '3');
    expect(model.count, 3);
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
    expect(model.count, 2);
  });
}
