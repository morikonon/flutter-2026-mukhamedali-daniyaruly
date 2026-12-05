import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../trips/trip.dart';
import 'expense.dart';
import 'expense_category.dart';
import 'expense_repository.dart';

// Расходы одной поездки. Здесь соединяются два ресурса (F5):
// бюджет берётся из Trip, траты — из expenses, остаток считается в модели.
class ExpensesModel extends ChangeNotifier {
  ExpensesModel(this._repo, this.trip);

  final ExpenseRepository _repo;
  Trip trip;

  List<Expense> items = const [];
  bool loading = false;
  ApiException? error;
  bool _disposed = false;

  double get total => items.fold(0, (sum, e) => sum + e.amount);

  double get left => trip.budget - total;

  bool get overBudget => left < 0;

  // доля бюджета для полоски прогресса: 0..1, даже если бюджет 0 или превышен
  double get progress =>
      trip.budget <= 0 ? 1 : (total / trip.budget).clamp(0, 1).toDouble();

  // сумма по каждой категории, только непустые, по убыванию
  List<(ExpenseCategory, double)> get byCategory {
    final sums = <ExpenseCategory, double>{};
    for (final e in items) {
      sums[e.category] = (sums[e.category] ?? 0) + e.amount;
    }
    return [for (final e in sums.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      items = await _repo.getForTrip(trip.id);
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    _notify();
  }

  // Ошибки add/delete ловит экран: форма или диалог покажут их сами.
  Future<Expense> add(Expense draft) async {
    final saved = await _repo.create(draft);
    items = [...items, saved];
    _notify();
    return saved;
  }

  Future<void> delete(Expense expense) async {
    await _repo.delete(expense.id);
    items = [
      for (final e in items)
        if (e.id != expense.id) e,
    ];
    _notify();
  }

  // после редактирования поездки (например, нового бюджета) пересчитываем остаток
  void updateTrip(Trip updated) {
    trip = updated;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
