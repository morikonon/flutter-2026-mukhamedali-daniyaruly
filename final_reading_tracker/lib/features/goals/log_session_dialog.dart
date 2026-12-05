import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_text.dart';
import '../../core/widgets/busy_button.dart';
import '../shelf/shelf_model.dart';
import 'goal_model.dart';
import 'goal_rules.dart';

// «Сколько прочитал сегодня»: сам отправляет запрос и закрывается только после ответа сервера.
class LogSessionDialog extends StatefulWidget {
  const LogSessionDialog({super.key});

  @override
  State<LogSessionDialog> createState() => _LogSessionDialogState();
}

class _LogSessionDialogState extends State<LogSessionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _pages = TextEditingController();
  String? _book;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<GoalModel>().log(
        int.parse(_pages.text),
        bookTitle: _book,
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = ErrorText.of(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [for (final e in context.watch<ShelfModel>().items) e.title];
    final error = _error;
    return AlertDialog(
      title: const Text('Log reading'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _pages,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pages read today',
                ),
                validator: (v) => GoalRules.pages(v, max: 1000),
              ),
              DropdownButtonFormField<String?>(
                initialValue: _book,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Book (optional)'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('No book')),
                  for (final t in titles)
                    DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (v) => setState(() => _book = v),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        BusyButton(busy: _saving, label: 'Save', onPressed: _save),
      ],
    );
  }
}
