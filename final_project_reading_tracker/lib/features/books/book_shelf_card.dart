import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shelf/shelf_entry.dart';
import '../shelf/shelf_model.dart';
import '../shelf/shelf_screen.dart';
import 'book.dart';
import 'book_with_shelf.dart';

// F5: карточка «эта книга на твоей полке» — соединение каталога и коллекции.
class BookShelfCard extends StatelessWidget {
  const BookShelfCard({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final joined = BookWithShelf.join(book, context.watch<ShelfModel>().items);
    final entry = joined.entry;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              joined.shelfLine,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (entry != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: entry.progress),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: Icon(entry == null ? Icons.bookmark_add : Icons.edit),
              label: Text(
                entry == null ? 'Add to my shelf' : 'Update progress',
              ),
              onPressed: () => ShelfScreen.openForm(
                context,
                entry ?? ShelfEntry.fromBook(book),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
