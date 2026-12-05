import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_repository.dart';

// Живёт столько же, сколько экран деталей. Флаг _disposed: если ушли со экрана
// во время загрузки, ответ приходит молча — без notifyListeners на мёртвом объекте.
class BookDetailModel extends ChangeNotifier {
  BookDetailModel(this._repo, this.book);

  final BookRepository _repo;
  final Book book;

  BookDetail? detail;
  bool loading = false;
  ApiException? error;
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      detail = await _repo.getDetail(book);
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
