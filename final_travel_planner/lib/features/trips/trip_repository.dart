import 'trip.dart';

abstract interface class TripRepository {
  // Сколько поездок приходит за один запрос (одна страница).
  static const pageSize = 10;

  // Страница поездок, отсортированных по дате начала; query ищет на сервере.
  Future<List<Trip>> getPage({String query = '', int page = 1});
  Future<Trip> getById(String id);
  Future<Trip> create(Trip draft);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}
