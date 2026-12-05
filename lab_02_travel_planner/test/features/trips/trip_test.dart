import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';

import 'trip_fixture.dart';

void main() {
  test('fromJson: int budget → double, null rating → null, dates parsed', () {
    final t = Trip.fromJson(tripJson);
    expect(t.budget, 2500.0);
    expect(t.rating, isNull);
    expect(t.startDate, DateTime(2027, 4, 1));
    expect(t.status, TripStatus.planned);
  });

  test('budget as a String → TypeError naming the field', () {
    expect(
      () => Trip.fromJson({...tripJson, 'budget': '2500'}),
      throwsA(
        isA<TypeError>().having((e) => '$e', 'message', contains('budget')),
      ),
    );
  });

  test('toJson → fromJson round trip', () {
    final t = Trip.fromJson(tripJson);
    expect(Trip.fromJson(t.toJson()).toJson(), t.toJson());
  });

  test('durationDays counts both ends: 1–10 April = 10 days', () {
    expect(Trip.fromJson(tripJson).durationDays, 10);
  });

  test('daysLeftFrom: days to start, never negative', () {
    final t = Trip.fromJson(tripJson);
    expect(t.daysLeftFrom(DateTime(2027, 3, 30, 18)), 2);
    expect(t.daysLeftFrom(DateTime(2027, 5, 1)), 0);
  });
}
