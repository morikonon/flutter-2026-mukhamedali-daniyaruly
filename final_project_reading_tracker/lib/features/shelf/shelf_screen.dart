import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/error_text.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import '../auth/auth_model.dart';
import '../settings/settings_action.dart';
import 'shelf_entry.dart';
import 'shelf_entry_tile.dart';
import 'shelf_filter_chips.dart';
import 'shelf_model.dart';

// Моя полка: фильтр по статусу, четыре состояния, создание/правка/удаление.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key, required this.onFindBook});

  final VoidCallback onFindBook;

  static Future<void> openForm(BuildContext context, ShelfEntry entry) async {
    final saved = await Navigator.pushNamed(
      context,
      Routes.shelfForm,
      arguments: entry,
    );
    if (saved is! ShelfEntry || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved "${saved.title}"')));
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My shelf'),
        actions: const [SettingsAction()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openForm(context, ShelfEntry.empty),
        icon: const Icon(Icons.add),
        label: const Text('Add book'),
      ),
      body: Column(
        children: [
          const ShelfFilterChips(),
          if (model.refreshError case final e?)
            StaleBanner(
              message: 'Could not refresh. ${ErrorText.of(e)}',
              onRetry: () => context.read<ShelfModel>().load(),
            ),
          Expanded(child: _body(context, model)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, ShelfModel model) {
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(
        error: e,
        onRetry: () => context.read<ShelfModel>().load(),
        onSignIn: () => context.read<AuthModel>().signOut(),
      );
    }
    if (model.items.isEmpty) {
      return EmptyView(
        icon: Icons.bookmarks_outlined,
        message: 'Your shelf is empty. Find a book and add it here.',
        actionLabel: 'Find a book',
        onAction: onFindBook,
      );
    }
    final visible = model.visible;
    if (visible.isEmpty) {
      return EmptyView(
        icon: Icons.filter_alt_off,
        message: 'No books with status "${model.filter?.label}".',
        actionLabel: 'Show all',
        onAction: () => context.read<ShelfModel>().setFilter(null),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<ShelfModel>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: visible.length,
        // Ключ по id: иначе State со спиннером удаления достанется соседней строке.
        itemBuilder: (_, i) =>
            ShelfEntryTile(key: ValueKey(visible[i].id), entry: visible[i]),
      ),
    );
  }
}
