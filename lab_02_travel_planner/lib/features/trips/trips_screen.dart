import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trip.dart';
import 'trip_tile.dart';
import 'trips_model.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  Future<void> _openForm(BuildContext context, [Trip? trip]) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: trip,
    );
    if (saved == null || !context.mounted) return;
    _snack(context, 'Saved: ${saved.countryName}');
  }

  Future<void> _delete(BuildContext context, Trip trip) async {
    final model = context.read<TripsModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete the trip to ${trip.countryName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // закрыли диалог тапом мимо → null, это тоже "нет"
    if (ok != true) return;
    try {
      await model.delete(trip);
    } on ApiException catch (e) {
      if (context.mounted) _snack(context, ErrorView.messageFor(e));
    }
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a trip',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: _body(context, model),
    );
  }

  Widget _body(BuildContext context, TripsModel model) {
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(error: e, onRetry: model.load);
    }
    if (model.items.isEmpty) {
      return EmptyView(
        message: 'No trips yet. Plan your first one.',
        actionLabel: 'Add a trip',
        onAction: () => _openForm(context),
      );
    }
    final trips = model.byStartDate;
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: trips.length,
        itemBuilder: (_, i) => TripTile(
          trip: trips[i],
          onTap: () => _openForm(context, trips[i]),
          onDelete: () => _delete(context, trips[i]),
        ),
      ),
    );
  }
}
