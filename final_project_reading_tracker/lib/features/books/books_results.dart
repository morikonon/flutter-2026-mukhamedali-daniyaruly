import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'book_card.dart';
import 'books_model.dart';

// Список результатов: на узком экране одна колонка, от 600 px — сетка.
// Сетка из строк Row, а не GridView с фиксированной высотой — крупный шрифт не обрежется.
class BooksResults extends StatelessWidget {
  const BooksResults({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BooksModel>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600
            ? (constraints.maxWidth / 300).floor()
            : 1;
        final rows = (model.items.length / columns).ceil();
        return NotificationListener<ScrollNotification>(
          // Докрутили почти до конца — просим следующую страницу у API.
          onNotification: (n) {
            if (n.metrics.extentAfter < 300) {
              context.read<BooksModel>().loadMore();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: () => context.read<BooksModel>().load(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: rows + 1,
              itemBuilder: (context, i) =>
                  i == rows ? _footer(context, model) : _row(model, i, columns),
            ),
          ),
        );
      },
    );
  }

  Widget _row(BooksModel model, int row, int columns) {
    final start = row * columns;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = start; i < start + columns; i++)
          Expanded(
            child: i < model.items.length
                ? BookCard(book: model.items[i])
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _footer(BuildContext context, BooksModel model) {
    final Widget child;
    if (model.loadingMore) {
      child = const CircularProgressIndicator();
    } else if (model.moreError != null) {
      child = TextButton.icon(
        onPressed: () => context.read<BooksModel>().loadMore(),
        icon: const Icon(Icons.refresh),
        label: const Text('Could not load more · Retry'),
      );
    } else if (model.hasMore) {
      child = TextButton(
        onPressed: () => context.read<BooksModel>().loadMore(),
        child: const Text('Load more'),
      );
    } else {
      child = Text('${model.items.length} of ${model.total} books');
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}
