import 'package:flutter/material.dart';

import 'book.dart';
import 'book_cover.dart';

class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final year = book.firstPublishYear;
    final pages = book.pages;
    return Column(
      children: [
        Center(child: BookCover(book: book, width: 120)),
        const SizedBox(height: 12),
        Text(
          book.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(book.authorLine, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            if (year != null) Chip(label: Text('First published $year')),
            if (pages != null) Chip(label: Text('$pages pages')),
          ],
        ),
      ],
    );
  }
}
