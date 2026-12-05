// Правила формы расхода отдельно от виджетов — у каждого есть тест.
abstract final class ExpenseValidators {
  static String? title(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required' : null;

  static String? amount(String? v) {
    final value = num.tryParse((v ?? '').replaceAll(',', '.'));
    if (value == null) return 'Enter a number';
    if (value <= 0) return 'Amount must be more than 0';
    return null;
  }
}
