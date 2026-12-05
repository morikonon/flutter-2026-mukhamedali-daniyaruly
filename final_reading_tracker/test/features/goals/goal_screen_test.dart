import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/goals/fake_session_repository.dart';
import 'package:reading_tracker/features/goals/goal_model.dart';
import 'package:reading_tracker/features/goals/goal_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  testWidgets('shows pages vs goal and logs a session', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final today = DateTime(2026, 12, 3, 12);
    final model = GoalModel(
      FakeSessionRepository(today: today),
      SharedPreferencesAsync(),
      clock: () => today,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => ShelfModel(FakeShelfRepository()),
          ),
          ChangeNotifierProvider(create: (_) => AuthModel(FakeStore())),
        ],
        child: const MaterialApp(home: GoalScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();
    expect(find.text('30 / 100 pages'), findsOneWidget);

    await tester.tap(find.text('Log reading'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '25');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('55 / 100 pages'), findsOneWidget);
  });
}
