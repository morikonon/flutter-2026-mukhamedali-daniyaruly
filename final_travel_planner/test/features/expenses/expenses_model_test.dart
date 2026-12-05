import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/expenses/expense.dart';
import 'package:travel_planner/features/expenses/expense_category.dart';
import 'package:travel_planner/features/expenses/expenses_model.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

// Italy из FakeTripRepository: бюджет 1800, в фейке на неё 900 + 60 + 140 = 1100.
final italy = Trip(
  id: '2',
  countryCode: 'IT',
  countryName: 'Italy',
  startDate: DateTime(2026, 6, 5),
  endDate: DateTime(2026, 6, 12),
  budget: 1800,
);

void main() {
  test(
    'load → only this trip, total and left joined with the budget',
    () async {
      final model = ExpensesModel(FakeExpenseRepository(), italy);
      await model.load();
      expect((model.items.length, model.total, model.left), (3, 1100.0, 700.0));
      expect(model.overBudget, isFalse);
    },
  );

  test('byCategory sums per category, biggest first', () async {
    final model = ExpensesModel(FakeExpenseRepository(), italy);
    await model.load();
    expect(model.byCategory.first, (ExpenseCategory.stay, 900.0));
    expect(model.byCategory, hasLength(3));
  });

  test('smaller budget after editing the trip → over budget', () async {
    final model = ExpensesModel(FakeExpenseRepository(), italy);
    await model.load();
    model.updateTrip(italy.copyWith(budget: 1000));
    expect((model.overBudget, model.progress), (true, 1.0));
  });

  test('add → appears in the list and in the total', () async {
    final model = ExpensesModel(FakeExpenseRepository(), italy);
    await model.load();
    await model.add(
      Expense(
        tripId: '2',
        title: 'Museum',
        amount: 30,
        category: ExpenseCategory.fun,
        date: DateTime(2026, 6, 10),
      ),
    );
    expect((model.items.length, model.total), (4, 1130.0));
  });

  test('load → NoConnection sets error', () async {
    final model = ExpensesModel(FakeExpenseRepository(fail: true), italy);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
  });
}
