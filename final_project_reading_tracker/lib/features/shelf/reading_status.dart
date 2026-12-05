import '../../core/api/field_type_error.dart';

// Статус записи на полке; на сервере хранится строкой name ("reading").
enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);
  final String label;

  static ReadingStatus fromName(Object? name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    throw FieldTypeError('status', ReadingStatus, name);
  }
}
