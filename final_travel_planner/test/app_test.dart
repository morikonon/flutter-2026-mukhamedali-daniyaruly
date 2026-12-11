import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/core/routes.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';
import 'package:travel_planner/features/expenses/expense_repository.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import 'core/storage/fake_secure_store.dart';

Widget appWith(String initialRoute) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return MultiProvider(
    providers: [
      Provider<ExpenseRepository>.value(value: FakeExpenseRepository()),
      ChangeNotifierProvider(
        create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
      ),
      ChangeNotifierProvider(
        create: (_) => AuthModel(FakeSecureStore(), delay: Duration.zero),
      ),
      ChangeNotifierProvider(
        create: (_) => CatalogueModel(FakeCountryRepository())..load(),
      ),
      ChangeNotifierProvider(
        create: (_) => TripsModel(FakeTripRepository())..load(),
      ),
    ],
    child: App(initialRoute: initialRoute),
  );
}

void main() {
  testWidgets('no token → login is the first screen', (tester) async {
    await tester.pumpWidget(appWith(Routes.login));
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('detail → form prefilled; dirty form asks before leaving', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(Routes.catalogue));
    await tester.pumpAndSettle();
    expect(find.byTooltip('My trips'), findsOneWidget);

    await tester.tap(find.text('Japan'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Add to my trips'), 200);
    await tester.tap(find.text('Add to my trips'));
    await tester.pumpAndSettle();
    expect(find.text('New trip'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Japan'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Japan'),
      'Nippon',
    );
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Add to my trips'), findsOneWidget);
  });

  testWidgets('trips → tap Italy → its expenses with the budget', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(Routes.trips));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italy'));
    await tester.pumpAndSettle();
    expect(find.text('\$1100 of \$1800'), findsOneWidget);
    expect(find.text('Hotel in Rome'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit trip'));
    await tester.pumpAndSettle();
    expect(find.text('Edit trip'), findsOneWidget);
  });

  testWidgets('settings: dark mode switch, sign out → login without back', (
    tester,
  ) async {
    await tester.pumpWidget(appWith(Routes.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });
}
