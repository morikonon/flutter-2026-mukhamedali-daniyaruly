import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

// Состояние каталога: поиск с debounce + подгрузка следующих страниц через page API.
class BooksModel extends ChangeNotifier {
  BooksModel(this._repo, {this.debounce = const Duration(milliseconds: 400)});

  static const defaultQuery = 'programming';

  final BookRepository _repo;
  final Duration debounce;

  Timer? _timer;
  // Номер последнего запроса: ответ на устаревший запрос просто выбрасываем.
  int _ticket = 0;
  bool _disposed = false;
  int _page = 0;

  String query = '';
  List<Book> items = const [];
  int total = 0;
  bool loading = false;
  bool loadingMore = false;
  ApiException? error;
  ApiException? moreError;
  DateTime? savedAt;
  String cachedQuery = '';

  bool get fromCache => savedAt != null;
  bool get hasMore => !fromCache && items.length < total;
  String get effectiveQuery =>
      query.trim().isEmpty ? defaultQuery : query.trim();

  // Текст баннера с возрастом кэша, без пакетов: минуты → часы → дни.
  String staleMessage(DateTime now) {
    final saved = savedAt;
    if (saved == null) return '';
    final minutes = now.difference(saved).inMinutes;
    final age = minutes < 1
        ? 'just now'
        : minutes < 60
        ? '$minutes min ago'
        : minutes < 60 * 24
        ? '${minutes ~/ 60} h ago'
        : '${minutes ~/ (60 * 24)} d ago';
    return 'Offline · results for "$cachedQuery" saved $age';
  }

  // Каждое нажатие клавиши перезапускает таймер — запрос уходит, когда пользователь замолчал.
  void onQueryChanged(String text) {
    query = text;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(load()));
  }

  Future<void> load() async {
    _timer?.cancel();
    final ticket = ++_ticket;
    loading = true;
    loadingMore = false;
    error = null;
    moreError = null;
    _notify();
    try {
      final page = await _repo.search(effectiveQuery, 1);
      if (ticket != _ticket || _disposed) return;
      items = page.items;
      total = page.total;
      savedAt = page.savedAt;
      cachedQuery = page.query;
      _page = 1;
    } on ApiException catch (e) {
      if (ticket != _ticket || _disposed) return;
      items = const [];
      error = e;
    }
    loading = false;
    _notify();
  }

  // Вызывается, когда список докрутили до низа; повторные вызовы во время загрузки игнорируются.
  Future<void> loadMore() async {
    if (loading || loadingMore || !hasMore) return;
    final ticket = _ticket;
    loadingMore = true;
    moreError = null;
    _notify();
    try {
      final page = await _repo.search(effectiveQuery, _page + 1);
      if (ticket != _ticket || _disposed) return;
      items = [...items, ...page.items];
      total = page.total;
      _page++;
    } on ApiException catch (e) {
      if (ticket != _ticket || _disposed) return;
      moreError = e;
    }
    loadingMore = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
