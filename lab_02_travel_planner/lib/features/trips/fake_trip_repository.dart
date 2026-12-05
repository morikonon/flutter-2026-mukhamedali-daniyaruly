import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

// Поездки в памяти: те же правила, что у сервера (id выдаёт "сервер", 404 на чужой id).
class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;
  int _nextId = 3;

  final _trips = [
    Trip(
      id: '1',
      countryCode: 'JP',
      countryName: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 2500,
      notes: 'Cherry blossom season',
      status: TripStatus.planned,
    ),
    Trip(
      id: '2',
      countryCode: 'IT',
      countryName: 'Italy',
      startDate: DateTime(2026, 6, 5),
      endDate: DateTime(2026, 6, 12),
      budget: 1800,
      rating: 5,
      status: TripStatus.done,
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  int _indexOf(String id) {
    final i = _trips.indexWhere((t) => t.id == id);
    if (i == -1) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<Trip>> getAll() async {
    await _wait();
    return List.of(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _wait();
    return _trips[_indexOf(id)];
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _wait();
    _trips[_indexOf(trip.id)] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _trips.removeAt(_indexOf(id));
  }
}
