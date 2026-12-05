import 'json_field_error.dart';

// То же, что `json[key] as T`, но при ошибке исключение знает имя поля (R15).
extension JsonRead on Map<String, dynamic> {
  T read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw JsonFieldError(key, T, value);
  }
}
