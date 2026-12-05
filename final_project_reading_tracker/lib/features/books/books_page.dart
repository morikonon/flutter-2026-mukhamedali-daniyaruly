import 'book.dart';

// Одна страница поиска. savedAt не null только если она из файлового кэша.
class BooksPage {
  const BooksPage({
    required this.items,
    required this.total,
    this.savedAt,
    this.query = '',
  });

  final List<Book> items;
  final int total;
  final DateTime? savedAt;
  final String query;

  bool get fromCache => savedAt != null;
}
