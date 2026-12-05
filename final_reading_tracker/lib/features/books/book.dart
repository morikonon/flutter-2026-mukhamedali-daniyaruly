import '../../core/api/json_field.dart';

// Книга из поиска Open Library (search.json → docs[]). Неизменяемая: только final и copyWith.
class Book {
  const Book({
    required this.key,
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
    this.pages,
    this.subjects = const [],
  });

  // "/works/OL45804W" — по нему же связываем книгу с полкой.
  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? pages;
  final List<String> subjects;

  String get authorLine =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String? get coverUrl => switch (coverId) {
    final id? => 'https://covers.openlibrary.org/b/id/$id-M.jpg',
    null => null,
  };

  factory Book.fromJson(Map<String, dynamic> json) {
    final authors = JsonField.read<List<dynamic>?>(json, 'author_name');
    final subjects = JsonField.read<List<dynamic>?>(json, 'subject');
    return Book(
      key: JsonField.read<String>(json, 'key'),
      title: JsonField.read<String>(json, 'title'),
      authors: [for (final a in authors ?? const []) '$a'],
      firstPublishYear: JsonField.read<num?>(
        json,
        'first_publish_year',
      )?.toInt(),
      coverId: JsonField.read<num?>(json, 'cover_i')?.toInt(),
      pages: JsonField.read<num?>(json, 'number_of_pages_median')?.toInt(),
      subjects: [for (final s in (subjects ?? const []).take(8)) '$s'],
    );
  }

  // Те же имена, что у API: кэш читается тем же fromJson.
  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': authors,
    'first_publish_year': firstPublishYear,
    'cover_i': coverId,
    'number_of_pages_median': pages,
    'subject': subjects,
  };

  Book copyWith({String? title, int? pages}) => Book(
    key: key,
    title: title ?? this.title,
    authors: authors,
    firstPublishYear: firstPublishYear,
    coverId: coverId,
    pages: pages ?? this.pages,
    subjects: subjects,
  );
}
