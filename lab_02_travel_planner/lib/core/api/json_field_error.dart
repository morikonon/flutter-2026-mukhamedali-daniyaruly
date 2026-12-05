// Обычный TypeError не называет поле; этот называет — репозиторий кладёт его в BadResponseException.
class JsonFieldError extends TypeError {
  JsonFieldError(this.field, this.expected, this.value);

  final String field;
  final Type expected;
  final Object? value;

  @override
  String toString() =>
      'field "$field": expected $expected, got ${value.runtimeType}';
}
