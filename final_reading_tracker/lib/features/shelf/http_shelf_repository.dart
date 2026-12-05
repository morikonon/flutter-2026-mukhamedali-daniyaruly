import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

// Полка на MockAPI.io: GET/POST/PUT/DELETE на /api/v1/shelf.
// Статусы проверяет ApiClient: POST ждёт 201, DELETE — 200 или 204.
class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api);

  final ApiClient _api;
  static const _path = '/api/v1/shelf';

  @override
  Future<List<ShelfEntry>> getAll() async {
    final data = await _api.getJson(_path);
    if (data is! List) {
      throw const BadResponseException('shelf: expected a list');
    }
    return [for (final e in data) _parse(e)];
  }

  @override
  Future<ShelfEntry> getById(String id) async =>
      _parse(await _api.getJson('$_path/$id'));

  // id выдаёт сервер — в теле POST его не отправляем.
  @override
  Future<ShelfEntry> create(ShelfEntry draft) async =>
      _parse(await _api.postJson(_path, draft.toJson()..remove('id')));

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async =>
      _parse(await _api.putJson('$_path/${entry.id}', entry.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  ShelfEntry _parse(Object? json) {
    try {
      return ShelfEntry.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      log('bad response in shelf: $e', name: 'api');
      throw BadResponseException('shelf: $e');
    }
  }
}
