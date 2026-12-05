import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip_validators.dart';

void main() {
  final start = DateTime(2027, 4, 10);

  test('end date before start → error under the end date', () {
    expect(
      TripValidators.endDate(start, DateTime(2027, 4, 9)),
      'End date must be after the start date',
    );
  });

  test('end date on the same day or later → ok', () {
    expect(TripValidators.endDate(start, start), isNull);
    expect(TripValidators.endDate(start, DateTime(2027, 4, 11)), isNull);
  });

  test('budget: number, not negative', () {
    expect(TripValidators.budget('abc'), 'Enter a number');
    expect(TripValidators.budget('-5'), 'Budget cannot be negative');
    expect(TripValidators.budget('1200.50'), isNull);
  });

  test('country code: exactly two letters', () {
    expect(TripValidators.countryCode('KZ'), isNull);
    expect(TripValidators.countryCode('KAZ'), isNotNull);
  });
}
