import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/catalogue_screen.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

void main() {
  testWidgets('offline view with Retry, Retry loads the data', (tester) async {
    const delay = Duration(seconds: 1);
    final repo = FakeCountryRepository(fail: true, delay: delay);
    final model = CatalogueModel(repo);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => TripsModel(FakeTripRepository()),
          ),
        ],
        child: const MaterialApp(home: CatalogueScreen()),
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
    expect(find.text('Kazakhstan'), findsOneWidget);
  });
}
