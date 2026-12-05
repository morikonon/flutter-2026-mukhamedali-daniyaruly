import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_with_shelf.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

import '../../support/fakes.dart';

void main() {
  final book = Book.fromJson(bookJson);

  test('join finds the shelf entry by bookKey', () {
    final joined = BookWithShelf.join(book, [ShelfEntry.fromJson(shelfJson)]);
    expect(joined.onShelf, isTrue);
    expect(joined.shelfLine, 'On your shelf: 24/96 pages');
  });

  test('join without a matching entry says so', () {
    final other = ShelfEntry.fromJson({...shelfJson, 'bookKey': '/works/Z'});
    final joined = BookWithShelf.join(book, [other]);
    expect(joined.onShelf, isFalse);
    expect(joined.shelfLine, 'Not on your shelf yet');
  });
}
