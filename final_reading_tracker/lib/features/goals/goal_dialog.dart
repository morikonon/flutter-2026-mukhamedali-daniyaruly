import 'package:flutter/material.dart';

import 'goal_rules.dart';

// Диалог «страниц в неделю»: возвращает число или null при Cancel.
class GoalDialog extends StatefulWidget {
  const GoalDialog({super.key, required this.current});

  final int current;

  @override
  State<GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _pages = TextEditingController(text: '${widget.current}');

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(context, int.parse(_pages.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Weekly goal'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          controller: _pages,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'Pages per week'),
          validator: GoalRules.pages,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
