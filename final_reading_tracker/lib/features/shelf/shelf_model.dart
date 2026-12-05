import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

// Состояние полки. Список меняется только ответом сервера — никаких локальных догадок.
class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo, {this.filter});

  final ShelfRepository _repo;
  bool _disposed = false;

  List<ShelfEntry> items = const [];
  bool loading = false;
  // error — когда показывать нечего; refreshError — список есть, но обновить не вышло.
  ApiException? error;
  ApiException? refreshError;
  ReadingStatus? filter;

  int get count => items.length;

  // Новый отсортированный список: серверный порядок в items не трогаем.
  List<ShelfEntry> get visible {
    final list = [
      for (final e in items)
        if (filter == null || e.status == filter) e,
    ];
    list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return list;
  }

  ShelfEntry? entryFor(String bookKey) {
    for (final e in items) {
      if (e.bookKey == bookKey) return e;
    }
    return null;
  }

  void setFilter(ReadingStatus? value) {
    filter = value;
    _notify();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    refreshError = null;
    _notify();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      if (items.isEmpty) {
        error = e;
      } else {
        refreshError = e;
      }
    }
    loading = false;
    _notify();
  }

  // Ошибку не глотаем: форма покажет её рядом с кнопкой Save.
  Future<ShelfEntry> save(ShelfEntry entry) async {
    final saved = entry.isNew
        ? await _repo.create(entry)
        : await _repo.update(entry);
    items = [
      for (final e in items)
        if (e.id != saved.id) e,
      saved,
    ];
    _notify();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    items = [
      for (final e in items)
        if (e.id != id) e,
    ];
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
