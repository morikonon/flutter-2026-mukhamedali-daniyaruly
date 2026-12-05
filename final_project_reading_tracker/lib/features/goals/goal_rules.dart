// Правила для полей «цель» и «страниц за сессию» — проверяются тестом без UI.
abstract final class GoalRules {
  static String? pages(String? value, {int max = 5000}) {
    final n = int.tryParse(value ?? '');
    if (n == null || n <= 0) return 'Enter a number above 0';
    if (n > max) return 'At most $max pages';
    return null;
  }
}
