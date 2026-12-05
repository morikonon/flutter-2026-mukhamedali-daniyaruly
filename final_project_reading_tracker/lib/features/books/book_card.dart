import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../shelf/shelf_model.dart';
import 'book.dart';
import 'book_cover.dart';

class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    // select: карточка перерисуется, только если эта книга появилась/исчезла на полке.
    final onShelf = context.select<ShelfModel, bool>(
      (m) => m.entryFor(book.key) != null,
    );
    final year = book.firstPublishYear;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Routes.bookDetail, arguments: book),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(book: book),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(book.authorLine),
                    if (year != null) Text('First published $year'),
                  ],
                ),
              ),
              if (onShelf)
                const Icon(
                  Icons.bookmark_added,
                  semanticLabel: 'On your shelf',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
