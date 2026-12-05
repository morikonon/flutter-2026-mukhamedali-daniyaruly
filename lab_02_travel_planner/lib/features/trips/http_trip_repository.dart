import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

// CRUD поездок на MockAPI: POST ждёт 201, DELETE — 200 или 204 (проверяет ApiClient).
class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;
  static const _path = '/api/v1/trips';

  @override
  Future<List<Trip>> getAll() async {
    final data = await _api.getJson(_path);
    if (data is! List) {
      throw const BadResponseException('trips: expected a list');
    }
    return [for (final e in data) _parse(e)];
  }

  @override
  Future<Trip> getById(String id) async =>
      _parse(await _api.getJson('$_path/$id'));

  // id для нового объекта выдаёт сервер, поэтому в теле его нет
  @override
  Future<Trip> create(Trip draft) async =>
      _parse(await _api.postJson(_path, draft.toJson()..remove('id')));

  @override
  Future<Trip> update(Trip trip) async =>
      _parse(await _api.putJson('$_path/${trip.id}', trip.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  Trip _parse(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('trips: item is not an object');
    }
    try {
      return Trip.fromJson(json);
    } on TypeError catch (e) {
      throw BadResponseException('trips: $e');
    } on FormatException catch (e) {
      throw BadResponseException('trips: bad date ${e.source}');
    } on ArgumentError catch (e) {
      throw BadResponseException('trips: field "status": ${e.message}');
    }
  }
}
