import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'expense_tile.dart';
import 'expenses_model.dart';

// Карточка "потрачено / бюджет": все числа считает ExpensesModel, здесь только показ.
class BudgetHeader extends StatelessWidget {
  const BudgetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ExpensesModel>();
    final colors = Theme.of(context).colorScheme;
    final leftText = m.overBudget
        ? 'Over budget by \$${(-m.left).toStringAsFixed(0)}'
        : '\$${m.left.toStringAsFixed(0)} left';
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '\$${m.total.toStringAsFixed(0)} of \$${m.trip.budget.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: m.progress,
              color: m.overBudget ? colors.error : null,
            ),
            const SizedBox(height: 8),
            Text(
              leftText,
              style: TextStyle(color: m.overBudget ? colors.error : null),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (category, sum) in m.byCategory)
                  Chip(
                    avatar: Icon(iconFor(category), size: 18),
                    label: Text(
                      '${category.label} \$${sum.toStringAsFixed(0)}',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
