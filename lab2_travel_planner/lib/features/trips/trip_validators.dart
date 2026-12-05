// Правила формы отдельно от виджетов — у каждого правила есть тест (R36).
abstract final class TripValidators {
  static String? required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required' : null;

  static String? countryCode(String? v) =>
      RegExp(r'^[A-Za-z]{2}$').hasMatch(v ?? '')
      ? null
      : 'Two letters, e.g. KZ';

  static String? budget(String? v) {
    final value = num.tryParse(v ?? '');
    if (value == null) return 'Enter a number';
    if (value < 0) return 'Budget cannot be negative';
    return null;
  }

  static String? startDate(DateTime? start) =>
      start == null ? 'Pick a date' : null;

  // зависит от другого поля: ошибка показывается под датой окончания
  static String? endDate(DateTime? start, DateTime? end) {
    if (end == null) return 'Pick a date';
    if (start != null && end.isBefore(start)) {
      return 'End date must be after the start date';
    }
    return null;
  }
}
