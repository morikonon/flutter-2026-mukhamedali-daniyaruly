import '../../core/api/json_field.dart';

// Вложенный объект из /works/{id}.json → links[]: { "title": ..., "url": ... }.
class BookLink {
  const BookLink({required this.title, required this.url});

  final String title;
  final String url;

  // Ссылка открывается только если это https — иначе кнопку не показываем.
  Uri? get uri => switch (Uri.tryParse(url)) {
    final u? when u.scheme == 'https' => u,
    _ => null,
  };

  factory BookLink.fromJson(Map<String, dynamic> json) => BookLink(
    title: JsonField.read<String>(json, 'title'),
    url: JsonField.read<String>(json, 'url'),
  );

  Map<String, dynamic> toJson() => {'title': title, 'url': url};
}
