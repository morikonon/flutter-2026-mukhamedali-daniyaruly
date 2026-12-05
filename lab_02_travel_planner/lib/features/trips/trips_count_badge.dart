import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'trips_model.dart';

// Кнопка "Мои поездки" со счётчиком в AppBar каталога.
class TripsCountBadge extends StatelessWidget {
  const TripsCountBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select, а не watch: бейдж перестраивается только когда меняется число поездок,
    // а не при каждом loading/error в TripsModel.
    final count = context.select<TripsModel, int>((m) => m.count);
    return IconButton(
      tooltip: 'My trips',
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.luggage),
      ),
      onPressed: () => Navigator.pushNamed(context, Routes.trips),
    );
  }
}
