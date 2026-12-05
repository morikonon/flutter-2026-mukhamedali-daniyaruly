import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_form_screen.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import 'trip_fixture.dart';

// Экран-хозяин: открывает форму и запоминает, что она вернула через pop.
Future<List<Trip?>> openForm(WidgetTester tester, Trip? trip) async {
  // высокий экран: вся форма построена сразу, без прокрутки
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final results = <Trip?>[];
  final model = TripsModel(FakeTripRepository());
  // в testWidgets время поддельное: Future.delayed фейка без runAsync не завершится
  await tester.runAsync(model.load);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: model,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await Navigator.push(
                context,
                MaterialPageRoute<Trip>(
                  builder: (_) => TripFormScreen(trip: trip),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  testWidgets('clean form closes without asking and returns null', (
    tester,
  ) async {
    final results = await openForm(tester, null);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(results, [null]);
  });

  testWidgets('Save never asks and returns the saved trip', (tester) async {
    final trip = Trip.fromJson(tripJson).copyWith(id: '1');
    final results = await openForm(tester, trip);
    await tester.enterText(find.widgetWithText(TextFormField, '2500'), '3000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(results.single?.budget, 3000);
  });

  testWidgets('empty form shows errors beside the fields', (tester) async {
    await openForm(tester, null);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Pick a date'), findsNWidgets(2));
    expect(find.text('Enter a number'), findsOneWidget);
  });
}
