import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

void main() {
  testWidgets('error state with Retry, Retry shows the trips', (tester) async {
    const delay = Duration(seconds: 1);
    final repo = FakeTripRepository(fail: true, delay: delay);
    final model = TripsModel(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: TripsScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pump(delay);
    expect(find.textContaining('Offline'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay);
    expect(find.text('Japan'), findsOneWidget);
  });
}
