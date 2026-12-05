import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/expenses/expenses_model.dart';
import 'package:travel_planner/features/expenses/expenses_screen.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';

import 'expenses_model_test.dart' show italy;

void main() {
  testWidgets('error with Retry, then the budget header and the list', (
    tester,
  ) async {
    const delay = Duration(seconds: 1);
    final repo = FakeExpenseRepository(fail: true, delay: delay);
    final model = ExpensesModel(repo, italy);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ExpensesScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pump(delay);
    expect(find.textContaining('Offline'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump(delay);
    expect(find.text('\$1100 of \$1800'), findsOneWidget);
    expect(find.text('\$700 left'), findsOneWidget);
    expect(find.text('Hotel in Rome'), findsOneWidget);
  });
}
