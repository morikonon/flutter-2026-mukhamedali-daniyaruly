import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/field_type_error.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

import '../../support/fakes.dart';

void main() {
  test('fromJson parses a MockAPI record', () {
    final e = ShelfEntry.fromJson(shelfJson);
    expect(e.status, ReadingStatus.reading);
    expect(e.startedAt, DateTime(2026, 11, 30));
    expect((e.rating, e.review), (null, null));
  });

  test('fromJson: totalPages as a String throws with the field name', () {
    expect(
      () => ShelfEntry.fromJson({...shelfJson, 'totalPages': '96'}),
      throwsA(
        isA<FieldTypeError>().having((e) => e.field, 'field', 'totalPages'),
      ),
    );
  });

  test('fromJson: unknown status is a type error, not a crash later', () {
    expect(
      () => ShelfEntry.fromJson({...shelfJson, 'status': 'lost'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('toJson → fromJson round trip', () {
    final e = ShelfEntry.fromJson(shelfJson).copyWith(rating: 4);
    final again = ShelfEntry.fromJson(e.toJson());
    expect((again.id, again.rating, again.pagesRead), ('7', 4, 24));
  });

  test('progress is pagesRead / totalPages, clamped to 0..1', () {
    final e = ShelfEntry.fromJson(shelfJson);
    expect(e.progress, 0.25);
    expect(e.copyWith(pagesRead: 500).progress, 1);
    expect(e.copyWith(totalPages: 0).progress, 0);
  });

  test('isFinished by status or by reading every page', () {
    final e = ShelfEntry.fromJson(shelfJson);
    expect(e.isFinished, isFalse);
    expect(e.copyWith(pagesRead: 96).isFinished, isTrue);
    expect(e.copyWith(status: ReadingStatus.finished).isFinished, isTrue);
  });
}
