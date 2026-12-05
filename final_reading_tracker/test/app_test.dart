import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/app.dart';
import 'package:reading_tracker/core/fake_failure.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/books/book_repository.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/goals/fake_session_repository.dart';
import 'package:reading_tracker/features/goals/goal_model.dart';
import 'package:reading_tracker/features/settings/settings_model.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';

// Тот же набор провайдеров, что в main.dart, только на фейках.
Widget appWith(AuthModel auth, {bool onboarded = true}) {
  final prefs = SharedPreferencesAsync();
  final books = FakeBookRepository();
  return MultiProvider(
    providers: [
      Provider.value(value: FakeFailure()),
      Provider<BookRepository>.value(value: books),
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider(
        create: (_) => SettingsModel(prefs, onboarded: onboarded),
      ),
      ChangeNotifierProvider(create: (_) => BooksModel(books)),
      ChangeNotifierProvider(create: (_) => ShelfModel(FakeShelfRepository())),
      ChangeNotifierProvider(
        create: (_) => GoalModel(FakeSessionRepository(), prefs),
      ),
    ],
    child: const App(),
  );
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('first launch shows onboarding', (tester) async {
    await tester.pumpWidget(appWith(AuthModel(FakeStore()), onboarded: false));
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('no stored token → login screen', (tester) async {
    await tester.pumpWidget(appWith(AuthModel(FakeStore())));
    expect(find.text('Sign in'), findsWidgets);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('stored token → app; sign out → back to login', (tester) async {
    final store = FakeStore()..token = 'tok';
    final auth = AuthModel(store, token: 'tok');
    await tester.pumpWidget(appWith(auth));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Clean Code 1'), findsOneWidget);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(store.token, isNull);
  });
}
