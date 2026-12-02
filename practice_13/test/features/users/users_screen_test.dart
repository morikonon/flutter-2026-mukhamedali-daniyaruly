import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13/features/settings/settings_model.dart';
import 'package:practice_13/features/users/users_model.dart';
import 'package:practice_13/features/users/users_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    const delay = Duration(seconds: 1);
    final model = UsersModel(FakeUserRepository(fail: true, delay: delay));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
          ),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pump(delay);

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay);
  });
}
