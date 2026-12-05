import '../../core/api/json_field.dart';
import '../books/book.dart';
import 'reading_status.dart';

// Запись на полке пользователя (ресурс /shelf на MockAPI).
class ShelfEntry {
  const ShelfEntry({
    required this.id,
    required this.bookKey,
    required this.title,
    this.author,
    required this.totalPages,
    this.pagesRead = 0,
    this.status = ReadingStatus.wantToRead,
    this.rating,
    this.review,
    this.startedAt,
  });

  // Черновик из книги каталога: id пустой → форма создаст запись через POST.
  factory ShelfEntry.fromBook(Book book) => ShelfEntry(
    id: '',
    bookKey: book.key,
    title: book.title,
    author: book.authors.isEmpty ? null : book.authors.first,
    totalPages: book.pages ?? 0,
  );

  static const empty = ShelfEntry(
    id: '',
    bookKey: '',
    title: '',
    totalPages: 0,
  );

  final String id;
  final String bookKey;
  final String title;
  final String? author;
  final int totalPages;
  final int pagesRead;
  final ReadingStatus status;
  final int? rating;
  final String? review;
  final DateTime? startedAt;

  bool get isNew => id.isEmpty;

  // Производные значения живут в модели, а не в build (R16).
  double get progress =>
      totalPages <= 0 ? 0 : (pagesRead / totalPages).clamp(0, 1).toDouble();

  bool get isFinished =>
      status == ReadingStatus.finished ||
      (totalPages > 0 && pagesRead >= totalPages);

  factory ShelfEntry.fromJson(Map<String, dynamic> json) {
    final started = JsonField.read<String?>(json, 'startedAt');
    return ShelfEntry(
      id: JsonField.read<String>(json, 'id'),
      bookKey: JsonField.read<String>(json, 'bookKey'),
      title: JsonField.read<String>(json, 'title'),
      author: JsonField.read<String?>(json, 'author'),
      totalPages: JsonField.read<num>(json, 'totalPages').toInt(),
      pagesRead: JsonField.read<num>(json, 'pagesRead').toInt(),
      status: ReadingStatus.fromName(json['status']),
      rating: JsonField.read<num?>(json, 'rating')?.toInt(),
      review: JsonField.read<String?>(json, 'review'),
      startedAt: started == null ? null : DateTime.parse(started),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookKey': bookKey,
    'title': title,
    'author': author,
    'totalPages': totalPages,
    'pagesRead': pagesRead,
    'status': status.name,
    'rating': rating,
    'review': review,
    'startedAt': startedAt?.toIso8601String(),
  };

  // Для nullable полей отдельный флаг clear…, иначе null нельзя отличить от «не менять».
  ShelfEntry copyWith({
    String? id,
    String? title,
    String? author,
    int? totalPages,
    int? pagesRead,
    ReadingStatus? status,
    int? rating,
    bool clearRating = false,
    String? review,
    DateTime? startedAt,
  }) => ShelfEntry(
    id: id ?? this.id,
    bookKey: bookKey,
    title: title ?? this.title,
    author: author ?? this.author,
    totalPages: totalPages ?? this.totalPages,
    pagesRead: pagesRead ?? this.pagesRead,
    status: status ?? this.status,
    rating: clearRating ? null : rating ?? this.rating,
    review: review ?? this.review,
    startedAt: startedAt ?? this.startedAt,
  );
}
