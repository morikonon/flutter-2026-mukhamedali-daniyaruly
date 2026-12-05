import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../shelf/reading_status.dart';
import '../shelf/shelf_model.dart';
import 'fake_failure_tile.dart';
import 'profile_photo.dart';
import 'settings_model.dart';

// Настройки и профиль: тема, фильтр полки по умолчанию, фото, выход.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await context.read<AuthModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhoto(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (v) => context.read<SettingsModel>().setDark(v),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<ReadingStatus?>(
              initialValue: settings.shelfFilter,
              decoration: const InputDecoration(
                labelText: 'Default shelf filter',
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All books')),
                for (final s in ReadingStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (v) {
                context.read<SettingsModel>().setShelfFilter(v);
                context.read<ShelfModel>().setFilter(v);
              },
            ),
          ),
          if (Env.useFakes) const FakeFailureTile(),
          ListTile(
            trailing: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            trailing: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
