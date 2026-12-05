import 'package:flutter/material.dart';

import 'book.dart';

// Обложка с запасным значком: у многих книг Open Library нет cover_i.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.width = 56});

  final Book book;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: width * 1.5,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.menu_book),
    );
    final url = book.coverUrl;
    if (url == null) return placeholder;
    return Image.network(
      url,
      width: width,
      height: width * 1.5,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
