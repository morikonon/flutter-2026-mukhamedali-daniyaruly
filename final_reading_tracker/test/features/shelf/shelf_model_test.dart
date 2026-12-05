import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/fake_failure.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  test('load → items from the repository', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    expect((model.count, model.loading, model.error), (3, false, null));
  });

  test('load → NoConnection with nothing shown is the error state', () async {
    final failure = FakeFailure()..next = const NoConnectionException();
    final model = ShelfModel(FakeShelfRepository(failure: failure));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
  });

  test('failed refresh keeps the list and remembers the last error', () async {
    final failure = FakeFailure();
    final model = ShelfModel(FakeShelfRepository(failure: failure));
    await model.load();
    failure.next = const ServerException(500);
    await model.load();
    expect(model.count, 3);
    expect(model.refreshError, isA<ServerException>());
  });

  test('save of a new entry adds what the server returned', () async {
    final model = ShelfModel(FakeShelfRepository(seed: []));
    final saved = await model.save(
      const ShelfEntry(id: '', bookKey: 'k', title: 'New', totalPages: 10),
    );
    expect(saved.id, isNotEmpty);
    expect(model.items.single.id, saved.id);
  });

  test('delete removes only after the server agreed', () async {
    final failure = FakeFailure();
    final model = ShelfModel(FakeShelfRepository(failure: failure));
    await model.load();
    failure.next = const NotFoundException();
    await expectLater(model.delete('1'), throwsA(isA<NotFoundException>()));
    expect(model.count, 3);
    failure.next = null;
    await model.delete('1');
    expect(model.count, 2);
  });

  test('visible filters and sorts by title without mutating items', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    final serverOrder = [for (final e in model.items) e.id];
    expect(model.visible.first.title, 'Clean Code 1');
    model.setFilter(ReadingStatus.finished);
    expect(model.visible.single.id, '2');
    expect([for (final e in model.items) e.id], serverOrder);
  });
}
