import '../../core/api/api_exception.dart';
import '../../core/fake_failure.dart';
import 'reading_session.dart';
import 'session_repository.dart';

// Сессии в памяти; даты считаются от «сегодня», чтобы демо-неделя не была пустой.
class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository({
    FakeFailure? failure,
    this.delay = Duration.zero,
    List<ReadingSession>? seed,
    DateTime? today,
  }) : failure = failure ?? FakeFailure(),
       _items = seed ?? _demo(today ?? DateTime.now());

  final FakeFailure failure;
  final Duration delay;
  final List<ReadingSession> _items;
  int _nextId = 100;

  static List<ReadingSession> _demo(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return [
      ReadingSession(id: '1', pages: 30, date: day, bookTitle: 'Clean Code 1'),
      ReadingSession(
        id: '2',
        pages: 25,
        date: day.subtract(const Duration(days: 8)),
        bookTitle: 'Clean Code 1',
      ),
    ];
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (failure.next case final e?) throw e;
  }

  @override
  Future<List<ReadingSession>> getAll() async {
    await _wait();
    return List.of(_items);
  }

  @override
  Future<ReadingSession> create(ReadingSession draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _items.length;
    _items.removeWhere((s) => s.id == id);
    if (_items.length == before) throw const NotFoundException();
  }
}
