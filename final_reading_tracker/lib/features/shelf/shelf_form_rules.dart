// Правила формы отдельно от виджета — их можно проверить обычным test().
abstract final class ShelfFormRules {
  static String? title(String? value) =>
      (value ?? '').trim().isEmpty ? 'Enter the book title' : null;

  static String? totalPages(String? value) {
    final n = int.tryParse(value ?? '');
    if (n == null || n <= 0) return 'Enter the number of pages';
    if (n > 20000) return 'That is too many pages';
    return null;
  }

  // Перекрёстное правило: прочитано не больше, чем страниц в книге.
  static String? pagesRead(String? read, String? total) {
    final r = int.tryParse(read ?? '');
    if (r == null || r < 0) return 'Enter 0 or more';
    final t = int.tryParse(total ?? '');
    if (t != null && r > t) return 'Cannot be more than $t pages';
    return null;
  }
}
