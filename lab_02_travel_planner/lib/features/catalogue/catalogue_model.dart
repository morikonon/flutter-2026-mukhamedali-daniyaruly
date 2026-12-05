import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

// Состояние каталога: загрузка / ошибка / список / из кэша. Без BuildContext и Navigator.
class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo, {this._region});

  final CountryRepository _repo;

  List<Country> items = const [];
  bool loading = false;
  bool fromCache = false;
  ApiException? error;
  String query = '';
  String? _region;
  String? get region => _region;

  int _request = 0;
  bool _disposed = false;

  Future<void> load() async {
    // номер запроса: ответ на старый поиск, пришедший позже нового, выбрасываем
    final ticket = ++_request;
    loading = true;
    error = null;
    _notify();
    try {
      final result = await _repo.search(query: query, region: _region);
      if (ticket != _request) return;
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (ticket != _request) return;
      error = e;
      items = const [];
      fromCache = false;
    }
    loading = false;
    _notify();
  }

  Future<void> search(String text) {
    query = text.trim();
    return load();
  }

  Future<void> setRegion(String? region) {
    _region = region;
    return load();
  }

  // R12: экран ушёл, модель уничтожена, а запрос ещё летит — ответ молча игнорируем.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
