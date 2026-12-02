import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'users_model.dart';
import 'widgets/empty_view.dart';
import 'widgets/error_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_tile.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final city = settings.city;
    final users = [
      for (final u in model.items)
        if (city == null || u.city == city) u,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (model.fromCache) OfflineBanner(onRetry: model.load),
          UsersHeader(
            count: users.length,
            city: city,
            onClear: () => settings.setCity(null),
          ),
          Expanded(
            child: switch (model) {
              UsersModel(loading: true, items: []) => const Center(
                child: CircularProgressIndicator(),
              ),
              UsersModel(:final error?) => ErrorView(
                error: error,
                onRetry: model.load,
              ),
              _ when users.isEmpty => const EmptyView(),
              _ => RefreshIndicator(
                onRefresh: model.load,
                child: ListView(
                  children: [for (final u in users) UserTile(user: u)],
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
