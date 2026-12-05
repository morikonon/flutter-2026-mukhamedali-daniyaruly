import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'reading_status.dart';
import 'shelf_model.dart';

class ShelfFilterChips extends StatelessWidget {
  const ShelfFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    // select: ряд чипов зависит только от фильтра, а не от всего списка.
    final filter = context.select<ShelfModel, ReadingStatus?>((m) => m.filter);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          for (final status in [null, ...ReadingStatus.values])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(status?.label ?? 'All'),
                selected: filter == status,
                onSelected: (_) => context.read<ShelfModel>().setFilter(status),
              ),
            ),
        ],
      ),
    );
  }
}
