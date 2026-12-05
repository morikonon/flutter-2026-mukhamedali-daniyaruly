import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../trips/trip.dart';
import 'budget_header.dart';
import 'expense.dart';
import 'expense_tile.dart';
import 'expenses_model.dart';

// Расходы одной поездки: бюджет сверху, список трат ниже, на планшете — рядом.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final model = context.read<ExpensesModel>();
    final saved = await Navigator.pushNamed<Expense>(
      context,
      Routes.expenseForm,
      arguments: model,
    );
    if (saved == null || !context.mounted) return;
    _snack(context, 'Added: ${saved.title}');
  }

  Future<void> _editTrip(BuildContext context) async {
    final model = context.read<ExpensesModel>();
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: model.trip,
    );
    if (saved != null) model.updateTrip(saved);
  }

  Future<void> _delete(BuildContext context, Expense expense) async {
    final model = context.read<ExpensesModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${expense.title}"?'),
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
    if (ok != true) return;
    try {
      await model.delete(expense);
    } on ApiException catch (e) {
      if (context.mounted) _snack(context, ErrorView.messageFor(e));
    }
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    // select: заголовок перестраивается только при смене названия страны
    final title = context.select<ExpensesModel, String>(
      (m) => m.trip.countryName,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editTrip(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add an expense',
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      // шире 600 px — бюджет слева, список справа (F6)
      body: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 600
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 320, child: BudgetHeader()),
                  Expanded(child: _list(context)),
                ],
              )
            : Column(
                children: [
                  const BudgetHeader(),
                  Expanded(child: _list(context)),
                ],
              ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final model = context.watch<ExpensesModel>();
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(error: e, onRetry: model.load);
    }
    if (model.items.isEmpty) {
      return EmptyView(
        message: 'No expenses yet.',
        actionLabel: 'Add an expense',
        onAction: () => _add(context),
      );
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: model.items.length,
        itemBuilder: (_, i) => ExpenseTile(
          expense: model.items[i],
          onDelete: () => _delete(context, model.items[i]),
        ),
      ),
    );
  }
}
