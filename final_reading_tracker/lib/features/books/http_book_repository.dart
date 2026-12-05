import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_repository.dart';
import 'books_cache.dart';
import 'books_page.dart';

// Каталог из Open Library: поиск идёт через параметры API (q, page, limit),
// а не фильтрацией всего списка у себя.
class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);

  final ApiClient _api;
  final BooksCache _cache;

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,number_of_pages_median,subject';

  @override
  Future<BooksPage> search(String query, int page) async {
    try {
      final data = await _api.getJson(
        '/search.json',
        query: {
          'q': query,
          'page': '$page',
          'limit': '${BookRepository.pageSize}',
          'fields': _fields,
        },
      );
      final result = _parsePage(data, query);
      if (page == 1) await _cache.save(result);
      return result;
    } on NoConnectionException {
      // Офлайн отдаём только первую страницу из кэша; дальше листать нечего.
      final saved = page == 1 ? await _cache.load() : null;
      if (saved == null) rethrow;
      return saved;
    }
  }

  @override
  Future<BookDetail> getDetail(Book book) async {
    final data = await _api.getJson('${book.key}.json');
    try {
      return BookDetail.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw _bad('work', e);
    }
  }

  BooksPage _parsePage(Object? data, String query) {
    try {
      final json = data as Map<String, dynamic>;
      final docs = json['docs'] as List<dynamic>;
      return BooksPage(
        query: query,
        total: (json['numFound'] as num).toInt(),
        items: [for (final d in docs) Book.fromJson(d as Map<String, dynamic>)],
      );
    } on TypeError catch (e) {
      throw _bad('books', e);
    }
  }

  // Сервер нарушил контракт: пишем в лог ресурс и поле, экрану — BadResponseException.
  BadResponseException _bad(String resource, TypeError e) {
    log('bad response in $resource: $e', name: 'api');
    return BadResponseException('$resource: $e');
  }
}
