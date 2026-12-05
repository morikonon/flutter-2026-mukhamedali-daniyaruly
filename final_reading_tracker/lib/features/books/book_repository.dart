import 'book.dart';
import 'book_detail.dart';
import 'books_page.dart';

// Экран и ChangeNotifier знают только этот интерфейс — Http или Fake решает main.dart.
abstract interface class BookRepository {
  static const pageSize = 20;

  Future<BooksPage> search(String query, int page);
  Future<BookDetail> getDetail(Book book);
}
