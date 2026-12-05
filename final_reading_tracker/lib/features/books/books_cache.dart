import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'book.dart';
import 'books_page.dart';

// Последняя удачная первая страница поиска — в Documents, не во временной папке:
// временную ОС может очистить, а это данные пользователя на офлайн.
class BooksCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/books_page.json');
  }

  Future<void> save(BooksPage page) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'query': page.query,
        'total': page.total,
        'savedAt': DateTime.now().toIso8601String(),
        'items': [for (final b in page.items) b.toJson()],
      }),
    );
  }

  Future<BooksPage?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>;
    return BooksPage(
      query: data['query'] as String,
      total: (data['total'] as num).toInt(),
      savedAt: DateTime.parse(data['savedAt'] as String),
      items: [for (final e in items) Book.fromJson(e as Map<String, dynamic>)],
    );
  }
}
