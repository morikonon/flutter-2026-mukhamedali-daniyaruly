import '../../core/api/json_read.dart';
import '../trips/trip.dart';
import 'expense_category.dart';

// Один расход внутри поездки; tripId связывает его с Trip на MockAPI.
class Expense {
  const Expense({
    this.id = '',
    required this.tripId,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  final String id;
  final String tripId;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json.read<String>('id'),
    tripId: json.read<String>('tripId'),
    title: json.read<String>('title'),
    amount: json.read<num>('amount').toDouble(),
    category: ExpenseCategory.values.byName(json.read<String>('category')),
    date: DateTime.parse(json.read<String>('date')),
    note: json.read<String?>('note'),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'tripId': tripId,
    'title': title,
    'amount': amount,
    'category': category.name,
    'date': Trip.formatDate(date),
    'note': note,
  };

  Expense copyWith({String? id}) => Expense(
    id: id ?? this.id,
    tripId: tripId,
    title: title,
    amount: amount,
    category: category,
    date: date,
    note: note,
  );
}
