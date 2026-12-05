import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

// Поездки в памяти: те же правила, что у сервера (id выдаёт "сервер", 404 на чужой id,
// поиск по стране, сортировка по дате, страницы по pageSize).
class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;

  // для тестов: сколько раз ходили за страницей и с каким поиском
  int pageRequests = 0;
  String? lastQuery;

  final _trips = [
    Trip(
      id: '1',
      countryCode: 'JP',
      countryName: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 2500,
      notes: 'Cherry blossom season',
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
    // ещё 10 поездок, чтобы в демо было видно вторую страницу
    for (final (i, (code, name)) in const [
      ('KZ', 'Kazakhstan'),
      ('TR', 'Turkey'),
      ('GE', 'Georgia'),
      ('AE', 'United Arab Emirates'),
      ('KR', 'South Korea'),
      ('FR', 'France'),
      ('ES', 'Spain'),
      ('DE', 'Germany'),
      ('TH', 'Thailand'),
      ('UZ', 'Uzbekistan'),
    ].indexed)
      Trip(
        id: '${i + 3}',
        countryCode: code,
        countryName: name,
        startDate: DateTime(2027, i + 1, 10),
        endDate: DateTime(2027, i + 1, 15),
        budget: 1000 + 100.0 * i,
      ),
  ];
  late int _nextId = _trips.length + 1;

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
  Future<List<Trip>> getPage({String query = '', int page = 1}) async {
    pageRequests++;
    lastQuery = query;
    await _wait();
    final q = query.toLowerCase();
    final found =
        _trips.where((t) => t.countryName.toLowerCase().contains(q)).toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return found
        .skip((page - 1) * TripRepository.pageSize)
        .take(TripRepository.pageSize)
        .toList();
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
