import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import '../auth/auth_model.dart';
import '../settings/settings_action.dart';
import 'books_model.dart';
import 'books_results.dart';

// Поиск книг: поле с debounce, баннер кэша и четыре состояния списка.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    context.read<BooksModel>().query = '';
    unawaited(context.read<BooksModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BooksModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a book'),
        actions: const [SettingsAction()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Title, author or subject',
                border: OutlineInputBorder(),
              ),
              onChanged: (text) =>
                  context.read<BooksModel>().onQueryChanged(text),
              onSubmitted: (_) => context.read<BooksModel>().load(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (model.fromCache)
            StaleBanner(
              message: model.staleMessage(DateTime.now()),
              onRetry: () => context.read<BooksModel>().load(),
            ),
          Expanded(child: _body(model)),
        ],
      ),
    );
  }

  Widget _body(BooksModel model) {
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(
        error: e,
        onRetry: () => context.read<BooksModel>().load(),
        onSignIn: () => context.read<AuthModel>().signOut(),
      );
    }
    if (model.items.isEmpty) {
      return EmptyView(
        icon: Icons.menu_book_outlined,
        message: 'No books found for "${model.effectiveQuery}".',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }
    return const BooksResults();
  }
}
