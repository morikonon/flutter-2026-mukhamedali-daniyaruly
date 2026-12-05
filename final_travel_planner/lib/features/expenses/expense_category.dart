// Категория расхода; на сервер уходит name ("food"), на экран — label.
// Иконки живут в expense_tile.dart: модель не знает про Flutter.
enum ExpenseCategory {
  food('Food'),
  transport('Transport'),
  stay('Stay'),
  fun('Fun'),
  other('Other');

  const ExpenseCategory(this.label);
  final String label;
}
