import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'reading_session.dart';
import 'session_repository.dart';

// Сессии чтения — второй ресурс на том же MockAPI-проекте.
class HttpSessionRepository implements SessionRepository {
  HttpSessionRepository(this._api);

  final ApiClient _api;
  static const _path = '/api/v1/sessions';

  @override
  Future<List<ReadingSession>> getAll() async {
    final data = await _api.getJson(_path);
    if (data is! List) {
      throw const BadResponseException('sessions: expected a list');
    }
    return [for (final e in data) _parse(e)];
  }

  @override
  Future<ReadingSession> create(ReadingSession draft) async =>
      _parse(await _api.postJson(_path, draft.toJson()..remove('id')));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  ReadingSession _parse(Object? json) {
    try {
      return ReadingSession.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      log('bad response in sessions: $e', name: 'api');
      throw BadResponseException('sessions: $e');
    }
  }
}
