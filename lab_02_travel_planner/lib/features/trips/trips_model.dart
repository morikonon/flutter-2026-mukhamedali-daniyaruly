import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

// Состояние "Мои поездки". Список меняется только по ответу сервера, не по догадке.
class TripsModel extends ChangeNotifier {
  TripsModel(this._repo);

  final TripRepository _repo;

  List<Trip> items = const [];
  bool loading = false;
  ApiException? error;
  bool _disposed = false;

  int get count => items.length;

  // новый список: порядок сервера в items не трогаем
  List<Trip> get byStartDate =>
      [...items]..sort((a, b) => a.startDate.compareTo(b.startDate));

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    _notify();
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
    super.dispose();
  }
}
