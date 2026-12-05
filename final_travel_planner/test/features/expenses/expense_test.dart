import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/json_field_error.dart';
import 'package:travel_planner/features/expenses/expense.dart';
import 'package:travel_planner/features/expenses/expense_category.dart';

import 'expense_fixture.dart';

void main() {
  test('fromJson → toJson keeps every field', () {
    final e = Expense.fromJson(expenseJson);
    expect((e.amount, e.category, e.note), (40.0, ExpenseCategory.food, null));
    expect(e.toJson(), expenseJson);
  });

  test('amount as a string → error naming the field', () {
    expect(
      () => Expense.fromJson({...expenseJson, 'amount': '40'}),
      throwsA(isA<JsonFieldError>()),
    );
  });
}
