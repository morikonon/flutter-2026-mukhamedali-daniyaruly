import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

import '../../support/fakes.dart';

Widget host(ShelfModel model) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: model),
    ChangeNotifierProvider(create: (_) => AuthModel(FakeStore())),
  ],
  child: MaterialApp(home: ShelfScreen(onFindBook: () {})),
);

void main() {
  testWidgets('delete asks first; Cancel keeps, Delete removes', (
    tester,
  ) async {
    final model = ShelfModel(FakeShelfRepository());
    await tester.pumpWidget(host(model));
    unawaited(model.load());
    await tester.pumpAndSettle();
    expect(find.text('Clean Code 1'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from shelf?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(model.count, 3);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Clean Code 1'), findsNothing);
    expect(model.count, 2);
  });

  testWidgets('empty shelf offers to find a book', (tester) async {
    final model = ShelfModel(FakeShelfRepository(seed: []));
    await tester.pumpWidget(host(model));
    unawaited(model.load());
    await tester.pumpAndSettle();
    expect(find.text('Find a book'), findsOneWidget);
  });
}
