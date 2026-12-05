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

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<TripsModel>().search('');
  }

  Future<void> _openForm(BuildContext context) async {
    final saved = await Navigator.pushNamed<Trip>(context, Routes.tripForm);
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
      appBar: AppBar(
        title: const Text('My trips'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: 'Search by country',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: model.search,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
        ),
      ),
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
    // пусто по разным причинам — и действие разное
    if (model.items.isEmpty && model.query.isNotEmpty) {
      return EmptyView(
        message: 'No trips match "${model.query}".',
        actionLabel: 'Clear search',
        onAction: _clearSearch,
      );
    }
    if (model.items.isEmpty) {
      return EmptyView(
        message: 'No trips yet. Plan your first one.',
        actionLabel: 'Add a trip',
        onAction: () => _openForm(context),
      );
    }
    final trips = model.items;
    return RefreshIndicator(
      onRefresh: model.load,
      // докрутили почти до конца → просим следующую страницу
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 200) model.loadMore();
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: trips.length + (model.hasMore ? 1 : 0),
          itemBuilder: (_, i) => i == trips.length
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              : TripTile(
                  trip: trips[i],
                  onTap: () => Navigator.pushNamed(
                    context,
                    Routes.expenses,
                    arguments: trips[i],
                  ),
                  onDelete: () => _delete(context, trips[i]),
                ),
        ),
      ),
    );
  }
}
