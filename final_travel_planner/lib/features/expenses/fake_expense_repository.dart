import '../../core/api/api_exception.dart';
import 'expense.dart';
import 'expense_category.dart';
import 'expense_repository.dart';

// Расходы в памяти; у поездки "2" (Italy) уже есть траты — для демо и тестов.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;
  int _nextId = 4;

  final _expenses = [
    Expense(
      id: '1',
      tripId: '2',
      title: 'Hotel in Rome',
      amount: 900,
      category: ExpenseCategory.stay,
      date: DateTime(2026, 6, 5),
    ),
    Expense(
      id: '2',
      tripId: '2',
      title: 'Train to Florence',
      amount: 60,
      category: ExpenseCategory.transport,
      date: DateTime(2026, 6, 8),
    ),
    Expense(
      id: '3',
      tripId: '2',
      title: 'Pizza and gelato',
      amount: 140,
      category: ExpenseCategory.food,
      date: DateTime(2026, 6, 9),
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Expense>> getForTrip(String tripId) async {
    await _wait();
    return [
      for (final e in _expenses)
        if (e.tripId == tripId) e,
    ];
  }

  @override
  Future<Expense> create(Expense draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _expenses.add(saved);
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _expenses.length;
    _expenses.removeWhere((e) => e.id == id);
    if (_expenses.length == before) throw const NotFoundException();
  }
}
