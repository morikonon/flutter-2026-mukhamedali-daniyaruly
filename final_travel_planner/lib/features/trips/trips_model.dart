import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

// Состояние "Мои поездки". Список меняется только по ответу сервера, не по догадке.
class TripsModel extends ChangeNotifier {
  TripsModel(this._repo, {this.debounce = const Duration(milliseconds: 400)});

  final TripRepository _repo;
  // пауза после последней буквы, прежде чем идти на сервер
  final Duration debounce;

  List<Trip> items = const [];
  bool loading = false;
  bool loadingMore = false;
  ApiException? error;
  String query = '';
  // false, когда сервер вернул неполную страницу — дальше листать нечего
  bool hasMore = true;
  int _page = 1;
  Timer? _debounceTimer;
  bool _disposed = false;

  int get count => items.length;

  // Первая страница: при открытии, по Retry, по pull-to-refresh и после поиска.
  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      final first = await _repo.getPage(query: query);
      items = first;
      _page = 1;
      hasMore = first.length == TripRepository.pageSize;
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    _notify();
  }

  // Следующая страница, когда список докрутили до конца.
  Future<void> loadMore() async {
    if (!hasMore || loading || loadingMore) return;
    loadingMore = true;
    _notify();
    try {
      final next = await _repo.getPage(query: query, page: _page + 1);
      items = [...items, ...next];
      _page++;
      hasMore = next.length == TripRepository.pageSize;
    } on ApiException catch (e) {
      error = e;
    }
    loadingMore = false;
    _notify();
  }

  // Поиск по мере ввода: каждая буква перезапускает таймер,
  // запрос уходит один — когда пользователь перестал печатать.
  void search(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      query = text.trim();
      load();
    });
  }

  // Ошибки create/update/delete не ловим здесь: форма или диалог покажут их сами.
  Future<Trip> create(Trip draft) async {
    final saved = await _repo.create(draft);
    items = [...items, saved];
    _notify();
    return saved;
  }

  Future<Trip> update(Trip trip) async {
    final saved = await _repo.update(trip);
    items = [for (final t in items) t.id == saved.id ? saved : t];
    _notify();
    return saved;
  }

  Future<void> delete(Trip trip) async {
    await _repo.delete(trip.id);
    items = [
      for (final t in items)
        if (t.id != trip.id) t,
    ];
    _notify();
  }

  // R12: запрос, завершившийся после dispose, не вызывает notifyListeners.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
