import '../../core/api/json_field.dart';

// Одна запись «сколько страниц прочитал в этот день» (ресурс /sessions на MockAPI).
class ReadingSession {
  const ReadingSession({
    required this.id,
    required this.pages,
    required this.date,
    this.bookTitle,
  });

  final String id;
  final int pages;
  final DateTime date;
  final String? bookTitle;

  factory ReadingSession.fromJson(Map<String, dynamic> json) => ReadingSession(
    id: JsonField.read<String>(json, 'id'),
    pages: JsonField.read<num>(json, 'pages').toInt(),
    date: DateTime.parse(JsonField.read<String>(json, 'date')),
    bookTitle: JsonField.read<String?>(json, 'bookTitle'),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'pages': pages,
    'date': date.toIso8601String(),
    'bookTitle': bookTitle,
  };

  ReadingSession copyWith({String? id, int? pages, DateTime? date}) =>
      ReadingSession(
        id: id ?? this.id,
        pages: pages ?? this.pages,
        date: date ?? this.date,
        bookTitle: bookTitle,
      );
}
