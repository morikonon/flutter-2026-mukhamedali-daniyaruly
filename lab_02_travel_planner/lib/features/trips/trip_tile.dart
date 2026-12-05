import 'package:flutter/material.dart';

import 'trip.dart';
import 'trip_status.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = trip;
    final when = t.status == TripStatus.done
        ? 'done${t.rating == null ? '' : ' · ${'★' * (t.rating ?? 0)}'}'
        : 'in ${t.daysLeft} days';
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(t.countryCode)),
        title: Text(t.countryName),
        subtitle: Text(
          '${t.dateRange} · ${t.durationDays} days\n'
          '\$${t.budget.toStringAsFixed(0)} · $when',
        ),
        isThreeLine: true,
        onTap: onTap,
        trailing: IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
