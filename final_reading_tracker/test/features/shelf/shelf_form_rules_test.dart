import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/shelf_form_rules.dart';

void main() {
  test('pages read cannot exceed total pages (cross-field)', () {
    expect(ShelfFormRules.pagesRead('120', '300'), isNull);
    expect(ShelfFormRules.pagesRead('300', '300'), isNull);
    expect(
      ShelfFormRules.pagesRead('301', '300'),
      'Cannot be more than 300 pages',
    );
  });

  test('pages read must be a non-negative number', () {
    expect(ShelfFormRules.pagesRead('', '300'), 'Enter 0 or more');
    expect(ShelfFormRules.pagesRead('-1', '300'), 'Enter 0 or more');
    // Пока общее число не введено, сравнивать не с чем — ошибки нет.
    expect(ShelfFormRules.pagesRead('50', ''), isNull);
  });

  test('title and total pages are required', () {
    expect(ShelfFormRules.title('  '), isNotNull);
    expect(ShelfFormRules.totalPages('0'), isNotNull);
    expect(ShelfFormRules.totalPages('250'), isNull);
  });
}
