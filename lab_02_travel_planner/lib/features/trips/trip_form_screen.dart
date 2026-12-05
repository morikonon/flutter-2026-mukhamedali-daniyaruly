import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/error_view.dart';
import '../catalogue/country.dart';
import 'date_field.dart';
import 'trip.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';

// Одна форма для создания и редактирования; trip != null — редактирование,
// country != null — новая поездка, заполненная из каталога.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.country});

  final Trip? trip;
  final Country? country;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.trip?.countryName ?? widget.country?.name.common ?? '',
  );
  late final _code = TextEditingController(
    text: widget.trip?.countryCode ?? widget.country?.code ?? '',
  );
  late final _budget = TextEditingController(
    text: widget.trip?.budget.toStringAsFixed(0) ?? '',
  );
  late final _notes = TextEditingController(text: widget.trip?.notes ?? '');
  final _startText = TextEditingController();
  final _endText = TextEditingController();

  DateTime? _start;
  DateTime? _end;
  late TripStatus _status = widget.trip?.status ?? TripStatus.planned;
  late int? _rating = widget.trip?.rating;
  bool _dirty = false;
  bool _saving = false;

  bool get _editing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    if (widget.trip case final t?) {
      _setStart(t.startDate);
      _setEnd(t.endDate);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _code, _budget, _notes, _startText, _endText]) {
      c.dispose();
    }
    super.dispose();
  }

  // смена текста контроллера вызывает didChange → Form.onChanged отметит форму "грязной"
  void _setStart(DateTime d) {
    _start = d;
    _startText.text = Trip.formatDate(d);
  }

  void _setEnd(DateTime d) {
    _end = d;
    _endText.text = Trip.formatDate(d);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final start = _start;
    final end = _end;
    if (start == null || end == null) return;
    final draft = Trip(
      id: widget.trip?.id ?? '',
      countryCode: _code.text.trim().toUpperCase(),
      countryName: _name.text.trim(),
      startDate: start,
      endDate: end,
      budget: num.parse(_budget.text).toDouble(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      rating: _rating,
      status: _status,
    );
    final model = context.read<TripsModel>();
    setState(() => _saving = true);
    try {
      final saved = _editing
          ? await model.update(draft)
          : await model.create(draft);
      if (!mounted) return;
      // Navigator.pop обходит PopScope — поэтому Save никогда не спрашивает
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(e))));
    }
  }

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
    if ((leave ?? false) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // чистая форма закрывается сразу, грязная — сначала спрашивает
    return PopScope<Trip>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_editing ? 'Edit trip' : 'New trip')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [..._fields(), const SizedBox(height: 24), _saveButton()],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    _text(_name, 'Country', TripValidators.required),
    _text(_code, 'Country code', TripValidators.countryCode),
    DateField(
      label: 'Start date',
      controller: _startText,
      initialDate: _start,
      onPicked: _setStart,
      validator: (_) => TripValidators.startDate(_start),
    ),
    DateField(
      label: 'End date',
      controller: _endText,
      initialDate: _end ?? _start,
      onPicked: _setEnd,
      validator: (_) => TripValidators.endDate(_start, _end),
    ),
    _text(_budget, 'Budget, USD', TripValidators.budget, number: true),
    DropdownButtonFormField<TripStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in TripStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: (v) => _status = v ?? _status,
    ),
    DropdownButtonFormField<int?>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        const DropdownMenuItem(value: null, child: Text('No rating')),
        for (var r = 1; r <= 5; r++)
          DropdownMenuItem(value: r, child: Text('★' * r)),
      ],
      onChanged: (v) => _rating = v,
    ),
    TextFormField(
      controller: _notes,
      decoration: const InputDecoration(labelText: 'Notes (optional)'),
      maxLines: 3,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
  ];

  Widget _text(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator, {
    bool number = false,
  }) => TextFormField(
    controller: controller,
    decoration: InputDecoration(labelText: label),
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    textInputAction: TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: validator,
  );

  // во время запроса кнопка выключена: двойной тап не отправит два POST (R26)
  Widget _saveButton() => FilledButton(
    onPressed: _saving ? null : _save,
    child: _saving
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save'),
  );
}
