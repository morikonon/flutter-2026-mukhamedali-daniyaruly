import '../../core/api/api_exception.dart';
import '../../core/fake_failure.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_link.dart';
import 'book_repository.dart';
import 'books_page.dart';

// Детерминированный каталог для USE_FAKES и тестов: 45 книг → три страницы по 20.
class FakeBookRepository implements BookRepository {
  FakeBookRepository({FakeFailure? failure, this.delay = Duration.zero})
    : failure = failure ?? FakeFailure();

  final FakeFailure failure;
  final Duration delay;

  // Каждый вызов search записывается — так тест проверяет debounce.
  final List<String> calls = [];

  static const _titles = [
    'Clean Code',
    'The Pragmatic Programmer',
    'Flutter in Action',
    'Dart Apprentice',
    'Design Patterns',
    'Refactoring',
    'Algorithms',
    'Introduction to Machine Learning',
    'The Mythical Man-Month',
  ];

  static final List<Book> _all = [
    for (var i = 0; i < 45; i++)
      Book(
        key: '/works/OL${1000 + i}W',
        title: '${_titles[i % _titles.length]} ${i ~/ _titles.length + 1}',
        authors: ['Author ${i % 7 + 1}'],
        firstPublishYear: 1990 + i,
        pages: 150 + i * 10,
        subjects: const ['Programming', 'Computers'],
      ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (failure.next case final e?) throw e;
  }

  @override
  Future<BooksPage> search(String query, int page) async {
    calls.add('$query#$page');
    await _wait();
    final q = query.toLowerCase();
    final found = [
      for (final b in _all)
        if (b.title.toLowerCase().contains(q) || q == 'programming') b,
    ];
    final start = (page - 1) * BookRepository.pageSize;
    return BooksPage(
      query: query,
      total: found.length,
      items: found.skip(start).take(BookRepository.pageSize).toList(),
    );
  }

  @override
  Future<BookDetail> getDetail(Book book) async {
    await _wait();
    if (!_all.any((b) => b.key == book.key)) throw const NotFoundException();
    return BookDetail(
      key: book.key,
      title: book.title,
      description: 'A demo description of "${book.title}" for offline mode.',
      subjects: book.subjects,
      links: const [
        BookLink(title: 'KBTU library', url: 'https://kbtu.edu.kz'),
      ],
      created: DateTime(2009, 10, 15),
    );
  }
}
