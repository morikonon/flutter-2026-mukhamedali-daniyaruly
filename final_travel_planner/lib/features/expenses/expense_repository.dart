import 'expense.dart';

abstract interface class ExpenseRepository {
  Future<List<Expense>> getForTrip(String tripId);
  Future<Expense> create(Expense draft);
  Future<void> delete(String id);
}
