import '../../core/api/json_read.dart';
import 'trip_status.dart';

// Поездка пользователя на MockAPI; id выдаёт сервер, у черновика id пустой.
class Trip {
  const Trip({
    this.id = '',
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    this.rating,
    this.status = TripStatus.planned,
  });

  final String id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int? rating;
  final TripStatus status;

  // Производные значения считаются здесь, а не в build() (R16).
  int get durationDays => endDate.difference(startDate).inDays + 1;

  int get daysLeft => daysLeftFrom(DateTime.now());

  // "сегодня" передаётся параметром, чтобы тест не зависел от текущей даты
  int daysLeftFrom(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final left = startDate.difference(day).inDays;
    return left < 0 ? 0 : left;
  }

  String get dateRange => '${formatDate(startDate)} → ${formatDate(endDate)}';

  static String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json.read<String>('id'),
    countryCode: json.read<String>('countryCode'),
    countryName: json.read<String>('countryName'),
    startDate: DateTime.parse(json.read<String>('startDate')),
    endDate: DateTime.parse(json.read<String>('endDate')),
    budget: json.read<num>('budget').toDouble(),
    notes: json.read<String?>('notes'),
    rating: json.read<num?>('rating')?.toInt(),
    status: TripStatus.values.byName(json.read<String>('status')),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': formatDate(startDate),
    'endDate': formatDate(endDate),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status.name,
  };

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    TripStatus? status,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    countryName: countryName ?? this.countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
    status: status ?? this.status,
  );
}
