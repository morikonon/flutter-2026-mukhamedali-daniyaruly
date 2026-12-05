import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/field_type_error.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_detail.dart';

import '../../support/fakes.dart';

void main() {
  test('Book.fromJson parses a search doc', () {
    final b = Book.fromJson(bookJson);
    expect(b.title, 'Fantastic Mr Fox');
    expect(b.authorLine, 'Roald Dahl');
    expect(b.pages, 96);
    expect(b.coverUrl, 'https://covers.openlibrary.org/b/id/6498519-M.jpg');
  });

  test('Book.fromJson: missing nullable fields stay null', () {
    final b = Book.fromJson({'key': '/works/X', 'title': 'T'});
    expect(b.authors, isEmpty);
    expect((b.coverUrl, b.pages), (null, null));
  });

  test('Book.fromJson: wrong type names the field', () {
    expect(
      () => Book.fromJson({...bookJson, 'cover_i': 'abc'}),
      throwsA(isA<FieldTypeError>().having((e) => e.field, 'field', 'cover_i')),
    );
  });

  test('Book toJson → fromJson round trip', () {
    final again = Book.fromJson(Book.fromJson(bookJson).toJson());
    expect((again.key, again.firstPublishYear), ('/works/OL45804W', 1970));
  });

  test('BookDetail parses nested description, links and created date', () {
    final d = BookDetail.fromJson(workJson);
    expect(d.description, 'A clever fox outwits farmers.');
    expect(d.links.single.uri?.host, 'en.wikipedia.org');
    expect(d.created?.year, 2009);
    final again = BookDetail.fromJson(d.toJson());
    expect(again.links.single.title, 'Wikipedia');
  });

  test('BookDetail: plain-string description and wrong title type', () {
    final d = BookDetail.fromJson({...workJson, 'description': 'Short'});
    expect(d.description, 'Short');
    expect(
      () => BookDetail.fromJson({...workJson, 'title': 5}),
      throwsA(isA<TypeError>()),
    );
  });
}
