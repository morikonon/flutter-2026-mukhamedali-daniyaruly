import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/error_text.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import '../auth/auth_model.dart';
import '../settings/settings_action.dart';
import 'goal_card.dart';
import 'goal_dialog.dart';
import 'goal_model.dart';
import 'log_session_dialog.dart';
import 'session_tile.dart';

// Недельная цель: карточка прогресса + сессии этой недели. От 600 px — две колонки.
class GoalScreen extends StatelessWidget {
  const GoalScreen({super.key});

  Future<void> _editGoal(BuildContext context) async {
    final goals = context.read<GoalModel>();
    final pages = await showDialog<int>(
      context: context,
      builder: (_) => GoalDialog(current: goals.goal),
    );
    if (pages != null) await goals.setGoal(pages);
  }

  Future<void> _log(BuildContext context) => showDialog<bool>(
    context: context,
    builder: (_) => const LogSessionDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final model = context.watch<GoalModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly goal'),
        actions: [
          IconButton(
            tooltip: 'Change goal',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editGoal(context),
          ),
          const SettingsAction(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _log(context),
        icon: const Icon(Icons.add),
        label: const Text('Log reading'),
      ),
      body: Column(
        children: [
          if (model.refreshError case final e?)
            StaleBanner(
              message: 'Could not refresh. ${ErrorText.of(e)}',
              onRetry: () => context.read<GoalModel>().load(),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth >= 600
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: GoalCard(),
                          ),
                        ),
                        Expanded(child: _sessions(context, model)),
                      ],
                    )
                  : Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: GoalCard(),
                        ),
                        Expanded(child: _sessions(context, model)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessions(BuildContext context, GoalModel model) {
    if (model.loading && model.sessions.isEmpty) return const LoadingView();
    if (model.error case final e?) {
      return ErrorView(
        error: e,
        onRetry: () => context.read<GoalModel>().load(),
        onSignIn: () => context.read<AuthModel>().signOut(),
      );
    }
    final week = model.week.sessions;
    if (week.isEmpty) {
      return EmptyView(
        icon: Icons.auto_stories_outlined,
        message: 'Nothing logged this week yet.',
        actionLabel: 'Log reading',
        onAction: () => _log(context),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<GoalModel>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: week.length,
        itemBuilder: (_, i) =>
            SessionTile(key: ValueKey(week[i].id), session: week[i]),
      ),
    );
  }
}
