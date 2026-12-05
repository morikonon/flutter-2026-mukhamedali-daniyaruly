import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_text.dart';
import '../../core/widgets/busy_button.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_form_rules.dart';
import 'shelf_model.dart';

// Одна форма на создание и правку. Возвращает сохранённую запись через pop.
class ShelfFormScreen extends StatefulWidget {
  const ShelfFormScreen({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.entry.title);
  late final _author = TextEditingController(text: widget.entry.author ?? '');
  late final _total = TextEditingController(
    text: _num(widget.entry.totalPages),
  );
  late final _read = TextEditingController(text: '${widget.entry.pagesRead}');
  late final _review = TextEditingController(text: widget.entry.review ?? '');
  late final _started = TextEditingController();
  late ReadingStatus _status = widget.entry.status;
  late int? _rating = widget.entry.rating;
  late DateTime? _startedAt = widget.entry.startedAt;
  bool _dirty = false;
  bool _saving = false;

  static String _num(int n) => n == 0 ? '' : '$n';

  @override
  void initState() {
    super.initState();
    _started.text = _dateText(_startedAt);
  }

  @override
  void dispose() {
    for (final c in [_title, _author, _total, _read, _review, _started]) {
      c.dispose();
    }
    super.dispose();
  }

  String _dateText(DateTime? d) => d == null
      ? ''
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedAt ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _startedAt = picked;
      _started.text = _dateText(picked);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = ShelfEntry(
      id: widget.entry.id,
      bookKey: widget.entry.bookKey.isEmpty
          ? 'manual:${_title.text.trim()}'
          : widget.entry.bookKey,
      title: _title.text.trim(),
      author: _orNull(_author.text),
      totalPages: int.parse(_total.text),
      pagesRead: int.parse(_read.text),
      status: _status,
      rating: _rating,
      review: _orNull(_review.text),
      startedAt: _startedAt,
    );
    setState(() => _saving = true);
    try {
      final saved = await context.read<ShelfModel>().save(draft);
      if (!mounted) return;
      // Navigator.pop не спрашивает PopScope — Save закрывает форму без диалога.
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorText.of(e))));
    }
  }

  // Грязная форма спрашивает перед уходом; чистая уходит молча.
  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.isNew ? 'Add to shelf' : 'Edit entry'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._bookFields(),
              ..._progressFields(),
              const SizedBox(height: 24),
              BusyButton(busy: _saving, label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _bookFields() => [
    TextFormField(
      controller: _title,
      decoration: const InputDecoration(labelText: 'Title'),
      textInputAction: TextInputAction.next,
      validator: ShelfFormRules.title,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    TextFormField(
      controller: _author,
      decoration: const InputDecoration(labelText: 'Author (optional)'),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    TextFormField(
      controller: _total,
      decoration: const InputDecoration(labelText: 'Total pages'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      validator: ShelfFormRules.totalPages,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    TextFormField(
      controller: _read,
      decoration: const InputDecoration(labelText: 'Pages read'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      validator: (v) => ShelfFormRules.pagesRead(v, _total.text),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
  ];

  List<Widget> _progressFields() => [
    DropdownButtonFormField<ReadingStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in ReadingStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: (v) => setState(() => _status = v ?? _status),
    ),
    DropdownButtonFormField<int?>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        const DropdownMenuItem(value: null, child: Text('No rating')),
        for (var i = 1; i <= 5; i++)
          DropdownMenuItem(value: i, child: Text('$i ★')),
      ],
      onChanged: (v) => setState(() => _rating = v),
    ),
    TextFormField(
      controller: _started,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Started on',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: _pickDate,
    ),
    TextFormField(
      controller: _review,
      decoration: const InputDecoration(labelText: 'Review (optional)'),
      maxLines: null,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
  ];
}
