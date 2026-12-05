import 'package:flutter/material.dart';

import '../trips/trip.dart';
import 'expense.dart';
import 'expense_category.dart';

// Иконка категории — это UI, поэтому она здесь, а не в enum.
IconData iconFor(ExpenseCategory c) => switch (c) {
  ExpenseCategory.food => Icons.restaurant,
  ExpenseCategory.transport => Icons.directions_bus,
  ExpenseCategory.stay => Icons.hotel,
  ExpenseCategory.fun => Icons.attractions,
  ExpenseCategory.other => Icons.receipt_long,
};

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, required this.onDelete});

  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final e = expense;
    return ListTile(
      leading: CircleAvatar(child: Icon(iconFor(e.category))),
      title: Text(e.title),
      subtitle: Text('${e.category.label} · ${Trip.formatDate(e.date)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('\$${e.amount.toStringAsFixed(0)}'),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
