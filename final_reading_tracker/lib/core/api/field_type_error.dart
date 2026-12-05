// Обычный TypeError не говорит, какое поле сломалось; этот — говорит,
// и репозиторий кладёт имя поля в BadResponseException.
class FieldTypeError extends TypeError {
  FieldTypeError(this.field, this.expected, this.actual);

  final String field;
  final Type expected;
  final Object? actual;

  @override
  String toString() =>
      "field '$field': expected $expected, got ${actual.runtimeType}";
}
