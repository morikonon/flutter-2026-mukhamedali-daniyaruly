import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/error_view.dart';
import '../../core/widgets/link_opener.dart';
import '../../core/widgets/loading_view.dart';
import '../auth/auth_model.dart';
import 'book_detail.dart';
import 'book_detail_model.dart';

// Подробности из /works/{id}.json: описание, темы, ссылки (вложенные объекты).
class BookDetailBody extends StatelessWidget {
  const BookDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BookDetailModel>();
    final detail = model.detail;
    if (model.loading && detail == null) {
      return const Padding(padding: EdgeInsets.all(24), child: LoadingView());
    }
    if (model.error case final e?) {
      return ErrorView(
        error: e,
        onRetry: () => context.read<BookDetailModel>().load(),
        onSignIn: () => context.read<AuthModel>().signOut(),
      );
    }
    if (detail == null) return const SizedBox.shrink();
    return _content(context, detail);
  }

  Widget _content(BuildContext context, BookDetail detail) {
    final text = Theme.of(context).textTheme;
    final created = detail.created;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About', style: text.titleMedium),
        const SizedBox(height: 4),
        Text(detail.description ?? 'No description on Open Library yet.'),
        if (created != null) ...[
          const SizedBox(height: 8),
          Text('Added to Open Library: ${created.year}', style: text.bodySmall),
        ],
        if (detail.subjects.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Subjects', style: text.titleMedium),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final s in detail.subjects) Chip(label: Text(s))],
          ),
        ],
        for (final link in detail.links)
          if (link.uri case final uri?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              trailing: const Icon(Icons.open_in_new),
              title: Text(link.title),
              onTap: () => LinkOpener.open(context, uri),
            ),
      ],
    );
  }
}
