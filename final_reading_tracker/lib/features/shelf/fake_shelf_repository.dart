import '../../core/api/api_exception.dart';
import '../../core/fake_failure.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

// Полка в памяти: ведёт себя как сервер (выдаёт id, 404 на чужой id), но без сети.
class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({
    FakeFailure? failure,
    this.delay = Duration.zero,
    List<ShelfEntry>? seed,
  }) : failure = failure ?? FakeFailure(),
       _items = seed ?? List.of(demo);

  final FakeFailure failure;
  final Duration delay;
  final List<ShelfEntry> _items;
  int _nextId = 100;

  static final demo = [
    ShelfEntry(
      id: '1',
      bookKey: '/works/OL1000W',
      title: 'Clean Code 1',
      author: 'Author 1',
      totalPages: 150,
      pagesRead: 60,
      status: ReadingStatus.reading,
      startedAt: DateTime(2026, 11, 20),
    ),
    const ShelfEntry(
      id: '2',
      bookKey: '/works/OL1001W',
      title: 'The Pragmatic Programmer 1',
      author: 'Author 2',
      totalPages: 160,
      pagesRead: 160,
      status: ReadingStatus.finished,
      rating: 5,
      review: 'Must read for every KBTU student.',
    ),
    const ShelfEntry(
      id: '3',
      bookKey: '/works/OL1002W',
      title: 'Flutter in Action 1',
      totalPages: 170,
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (failure.next case final e?) throw e;
  }

  int _indexOf(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wait();
    return List.of(_items);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wait();
    return _items[_indexOf(id)];
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wait();
    _items[_indexOf(entry.id)] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeAt(_indexOf(id));
  }
}
