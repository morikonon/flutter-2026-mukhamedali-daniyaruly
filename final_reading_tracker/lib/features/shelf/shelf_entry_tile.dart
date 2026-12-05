import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_text.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';
import 'shelf_screen.dart';

// Строка полки с меню Edit/Delete; пока идёт удаление — спиннер вместо меню.
class ShelfEntryTile extends StatefulWidget {
  const ShelfEntryTile({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  State<ShelfEntryTile> createState() => _ShelfEntryTileState();
}

class _ShelfEntryTileState extends State<ShelfEntryTile> {
  bool _deleting = false;

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from shelf?'),
        content: Text(
          '"${widget.entry.title}" and its progress will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await context.read<ShelfModel>().delete(widget.entry.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorText.of(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    return ListTile(
      onTap: () => ShelfScreen.openForm(context, e),
      title: Text(e.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${e.author ?? 'Unknown author'} · ${e.status.label}'),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: e.progress),
          Text('${e.pagesRead}/${e.totalPages} pages'),
        ],
      ),
      trailing: _deleting
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<String>(
              onSelected: (action) => action == 'edit'
                  ? ShelfScreen.openForm(context, e)
                  : _delete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
    );
  }
}
