import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/fake_failure.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/books/book_repository.dart';
import 'features/books/books_cache.dart';
import 'features/books/books_model.dart';
import 'features/books/fake_book_repository.dart';
import 'features/books/http_book_repository.dart';
import 'features/goals/fake_session_repository.dart';
import 'features/goals/goal_model.dart';
import 'features/goals/http_session_repository.dart';
import 'features/goals/session_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/reading_status.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';

// Единственная точка сборки: только здесь решается Http или Fake.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Всё сохранённое читаем до runApp — первый кадр уже в нужной теме.
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkKey) ?? false;
  final onboarded = await prefs.getBool(SettingsModel.onboardedKey) ?? false;
  final filterName = await prefs.getString(SettingsModel.filterKey);
  final filter = ReadingStatus.values.asNameMap()[filterName];
  final avatar = await prefs.getString(SettingsModel.avatarKey);
  final goal = await prefs.getInt(GoalModel.goalKey) ?? GoalModel.defaultGoal;

  const store = SecureStore();
  final auth = AuthModel(store, token: await store.readToken());
  final failure = FakeFailure();

  final BookRepository books;
  final ShelfRepository shelf;
  final SessionRepository sessions;
  if (Env.useFakes) {
    const delay = Duration(milliseconds: 500);
    books = FakeBookRepository(failure: failure, delay: delay);
    shelf = FakeShelfRepository(failure: failure, delay: delay);
    sessions = FakeSessionRepository(failure: failure, delay: delay);
  } else {
    final ownApi = ApiClient.live(
      host: Env.shelfHost,
      store: store,
      onUnauthorized: () => unawaited(auth.signOut()),
    );
    books = HttpBookRepository(
      ApiClient.live(host: Env.booksHost),
      BooksCache(),
    );
    shelf = HttpShelfRepository(ownApi);
    sessions = HttpSessionRepository(ownApi);
  }

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: failure),
        Provider<BookRepository>.value(value: books),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            onboarded: onboarded,
            shelfFilter: filter,
            avatarPath: avatar,
          ),
        ),
        ChangeNotifierProvider(create: (_) => BooksModel(books)),
        ChangeNotifierProvider(
          create: (_) => ShelfModel(shelf, filter: filter),
        ),
        ChangeNotifierProvider(
          create: (_) => GoalModel(sessions, prefs, goal: goal),
        ),
      ],
      child: const App(),
    ),
  );
}
