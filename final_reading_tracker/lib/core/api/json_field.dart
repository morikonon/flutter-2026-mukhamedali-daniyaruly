import 'field_type_error.dart';

// Типизированное чтение поля из JSON: вместо `json['x'] as num` пишем
// JsonField.read<num>(json, 'x') — при ошибке видно имя поля.
abstract final class JsonField {
  static T read<T>(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is T) return value;
    throw FieldTypeError(key, T, value);
  }
}
