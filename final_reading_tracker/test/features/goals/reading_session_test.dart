import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/field_type_error.dart';
import 'package:reading_tracker/features/goals/reading_session.dart';

import '../../support/fakes.dart';

void main() {
  test('fromJson parses a session and round-trips', () {
    final s = ReadingSession.fromJson(sessionJson);
    expect((s.pages, s.date.day), (20, 2));
    final again = ReadingSession.fromJson(s.toJson());
    expect((again.id, again.bookTitle), ('3', 'Fantastic Mr Fox'));
  });

  test('fromJson: pages as a String names the field', () {
    expect(
      () => ReadingSession.fromJson({...sessionJson, 'pages': '20'}),
      throwsA(isA<FieldTypeError>().having((e) => e.field, 'field', 'pages')),
    );
  });
}
