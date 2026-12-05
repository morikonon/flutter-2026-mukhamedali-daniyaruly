import '../shelf/shelf_entry.dart';
import 'book.dart';

// F5: соединяем книгу из каталога с записью на полке по bookKey.
// Делается в модели, а не в build — чтобы было что проверить тестом.
class BookWithShelf {
  const BookWithShelf(this.book, this.entry);

  final Book book;
  final ShelfEntry? entry;

  bool get onShelf => entry != null;

  String get shelfLine => switch (entry) {
    final e? => 'On your shelf: ${e.pagesRead}/${e.totalPages} pages',
    null => 'Not on your shelf yet',
  };

  static BookWithShelf join(Book book, List<ShelfEntry> shelf) {
    for (final e in shelf) {
      if (e.bookKey == book.key) return BookWithShelf(book, e);
    }
    return BookWithShelf(book, null);
  }
}
