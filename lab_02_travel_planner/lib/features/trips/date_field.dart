import 'package:flutter/material.dart';

// Поле даты только для чтения: текст меняется лишь через showDatePicker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.controller,
    required this.initialDate,
    required this.onPicked,
    required this.validator,
  });

  final String label;
  final TextEditingController controller;
  final DateTime? initialDate;
  final ValueChanged<DateTime> onPicked;
  final FormFieldValidator<String> validator;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      onTap: () => _pick(context),
      validator: validator,
    );
  }
}
