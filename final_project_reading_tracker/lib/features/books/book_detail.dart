import '../../core/api/json_field.dart';
import 'book_link.dart';

// Подробности книги из /works/{id}.json — тут вложенные объекты:
// description бывает строкой или {type, value}, created — {type, value: дата}, links — список.
class BookDetail {
  const BookDetail({
    required this.key,
    required this.title,
    this.description,
    this.subjects = const [],
    this.links = const [],
    this.created,
  });

  final String key;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<BookLink> links;
  final DateTime? created;

  factory BookDetail.fromJson(Map<String, dynamic> json) {
    final links = JsonField.read<List<dynamic>?>(json, 'links') ?? const [];
    final subjects = JsonField.read<List<dynamic>?>(json, 'subjects');
    final created = JsonField.read<Map<String, dynamic>?>(json, 'created');
    final createdAt = switch (created) {
      final c? => JsonField.read<String?>(c, 'value'),
      null => null,
    };
    return BookDetail(
      key: JsonField.read<String>(json, 'key'),
      title: JsonField.read<String>(json, 'title'),
      description: _description(json['description']),
      subjects: [for (final s in (subjects ?? const []).take(12)) '$s'],
      links: [
        for (final l in links) BookLink.fromJson(l as Map<String, dynamic>),
      ],
      created: createdAt == null ? null : DateTime.parse(createdAt),
    );
  }

  // Open Library отдаёт описание в двух формах — принимаем обе.
  static String? _description(Object? raw) => switch (raw) {
    String text => text,
    {'value': String text} => text,
    _ => null,
  };

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'description': description,
    'subjects': subjects,
    'links': [for (final l in links) l.toJson()],
    'created': switch (created) {
      final c? => {'type': '/type/datetime', 'value': c.toIso8601String()},
      null => null,
    },
  };
}
