import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/expenses/expense_validators.dart';

void main() {
  test('title is required', () {
    expect(ExpenseValidators.title('  '), 'Required');
    expect(ExpenseValidators.title('Taxi'), isNull);
  });

  test('amount must be a positive number, comma allowed', () {
    expect(ExpenseValidators.amount('abc'), 'Enter a number');
    expect(ExpenseValidators.amount('0'), 'Amount must be more than 0');
    expect(ExpenseValidators.amount('12,5'), isNull);
  });
}
