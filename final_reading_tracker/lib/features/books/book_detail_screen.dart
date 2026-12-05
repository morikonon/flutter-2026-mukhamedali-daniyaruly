import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/link_opener.dart';
import 'book.dart';
import 'book_detail_body.dart';
import 'book_detail_model.dart';
import 'book_header.dart';
import 'book_repository.dart';
import 'book_shelf_card.dart';

// Детали книги. Модель живёт ровно столько, сколько экран: Provider сам вызовет dispose.
class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  // Ссылку собираем из ключа книги, а не склеиваем строку руками.
  Uri get _webUri =>
      Uri(scheme: 'https', host: 'openlibrary.org', path: book.key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          BookDetailModel(context.read<BookRepository>(), book)..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(book.title),
          actions: [
            IconButton(
              tooltip: 'Open in browser',
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => LinkOpener.open(context, _webUri),
            ),
          ],
        ),
        // От 600 px шапка слева, подробности справа; на телефоне — одной колонкой.
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  BookHeader(book: book),
                  BookShelfCard(book: book),
                  const BookDetailBody(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth * 0.4,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      BookHeader(book: book),
                      BookShelfCard(book: book),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [BookDetailBody()],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
