import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'goal_model.dart';

// Прогресс недели: страницы против цели и полоска.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final week = context.watch<GoalModel>().week;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This week', style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              '${week.pages} / ${week.goal} pages',
              style: text.headlineMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: week.progress, minHeight: 10),
            const SizedBox(height: 8),
            Text(
              week.reached
                  ? 'Goal reached — great job!'
                  : '${week.pagesLeft} pages left · ${week.daysLeft} days after today',
            ),
          ],
        ),
      ),
    );
  }
}
