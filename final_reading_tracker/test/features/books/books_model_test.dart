import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/fake_failure.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';

void main() {
  test('load → first page of data', () async {
    final model = BooksModel(FakeBookRepository());
    await model.load();
    expect((model.items.length, model.total, model.hasMore), (20, 45, true));
    expect(model.error, isNull);
  });

  test('load → NoConnection becomes the error state', () async {
    final failure = FakeFailure()..next = const NoConnectionException();
    final model = BooksModel(FakeBookRepository(failure: failure));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('typing fast sends one request after the debounce', () async {
    final repo = FakeBookRepository();
    final model = BooksModel(repo, debounce: const Duration(milliseconds: 20));
    model
      ..onQueryChanged('c')
      ..onQueryChanged('cl')
      ..onQueryChanged('clean');
    expect(repo.calls, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repo.calls, ['clean#1']);
    expect(model.items.every((b) => b.title.startsWith('Clean')), isTrue);
  });

  test('loadMore asks the API for the next page until the total', () async {
    final repo = FakeBookRepository();
    final model = BooksModel(repo);
    await model.load();
    await model.loadMore();
    await model.loadMore();
    await model.loadMore();
    expect(model.items.length, 45);
    expect(model.hasMore, isFalse);
    expect(repo.calls, ['programming#1', 'programming#2', 'programming#3']);
  });

  test('a double loadMore while in flight sends one request', () async {
    final repo = FakeBookRepository(delay: const Duration(milliseconds: 5));
    final model = BooksModel(repo);
    await model.load();
    await Future.wait([model.loadMore(), model.loadMore()]);
    expect(repo.calls, ['programming#1', 'programming#2']);
  });

  test('disposed mid-load: the late answer is ignored quietly', () async {
    final model = BooksModel(
      FakeBookRepository(delay: const Duration(milliseconds: 5)),
    );
    final pending = model.load();
    model.dispose();
    await pending;
    expect(model.items, isEmpty);
  });

  test('stale banner text shows the cache age', () {
    final model = BooksModel(FakeBookRepository())
      ..savedAt = DateTime(2026, 12, 1, 10)
      ..cachedQuery = 'fox';
    expect(
      model.staleMessage(DateTime(2026, 12, 1, 12, 5)),
      'Offline · results for "fox" saved 2 h ago',
    );
  });
}
