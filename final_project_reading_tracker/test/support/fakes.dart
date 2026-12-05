import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/books/books_cache.dart';
import 'package:reading_tracker/features/books/books_page.dart';

// Тестовые заменители хранилищ: без platform channels, всё в памяти.
class FakeStore implements SecureStore {
  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

class FakeBooksCache implements BooksCache {
  BooksPage? saved;

  @override
  Future<void> save(BooksPage page) async => saved = BooksPage(
    items: page.items,
    total: page.total,
    query: page.query,
    savedAt: DateTime(2026, 12, 1, 10),
  );

  @override
  Future<BooksPage?> load() async => saved;
}

const bookJson = <String, dynamic>{
  'key': '/works/OL45804W',
  'title': 'Fantastic Mr Fox',
  'author_name': ['Roald Dahl'],
  'first_publish_year': 1970,
  'cover_i': 6498519,
  'number_of_pages_median': 96,
  'subject': ['Animals', 'Foxes'],
};

const workJson = <String, dynamic>{
  'key': '/works/OL45804W',
  'title': 'Fantastic Mr Fox',
  'description': {
    'type': '/type/text',
    'value': 'A clever fox outwits farmers.',
  },
  'subjects': ['Animals', 'Foxes'],
  'links': [
    {
      'title': 'Wikipedia',
      'url': 'https://en.wikipedia.org/wiki/Fantastic_Mr_Fox',
    },
  ],
  'created': {'type': '/type/datetime', 'value': '2009-10-15T11:34:21.437031'},
};

const shelfJson = <String, dynamic>{
  'id': '7',
  'bookKey': '/works/OL45804W',
  'title': 'Fantastic Mr Fox',
  'author': 'Roald Dahl',
  'totalPages': 96,
  'pagesRead': 24,
  'status': 'reading',
  'rating': null,
  'review': null,
  'startedAt': '2026-11-30T00:00:00.000',
};

const sessionJson = <String, dynamic>{
  'id': '3',
  'pages': 20,
  'date': '2026-12-02T18:30:00.000',
  'bookTitle': 'Fantastic Mr Fox',
};
