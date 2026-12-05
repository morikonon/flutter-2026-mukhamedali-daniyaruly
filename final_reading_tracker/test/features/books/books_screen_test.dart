import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/fake_failure.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import '../../support/fakes.dart';

void main() {
  testWidgets('ServerException(503) shows the status and Retry recovers', (
    tester,
  ) async {
    final failure = FakeFailure()..next = const ServerException(503);
    final model = BooksModel(FakeBookRepository(failure: failure));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider(
            create: (_) => ShelfModel(FakeShelfRepository()),
          ),
          ChangeNotifierProvider(create: (_) => AuthModel(FakeStore())),
        ],
        child: const MaterialApp(home: BooksScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();
    expect(find.text('Server error (503). Try again.'), findsOneWidget);

    failure.next = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Clean Code 1'), findsOneWidget);
  });
}
