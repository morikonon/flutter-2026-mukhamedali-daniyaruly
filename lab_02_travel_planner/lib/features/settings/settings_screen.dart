import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../catalogue/catalogue_model.dart';
import 'profile_photo.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthModel>().logout();
    if (!context.mounted) return;
    // убираем весь стек: кнопкой "назад" в каталог без токена не вернуться
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  Future<void> _setRegion(BuildContext context, String? region) async {
    final catalogue = context.read<CatalogueModel>();
    await context.read<SettingsModel>().setRegion(region);
    await catalogue.setRegion(region);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const ProfilePhoto(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String?>(
              initialValue: settings.region,
              decoration: const InputDecoration(labelText: 'Default region'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All regions')),
                for (final r in SettingsModel.regions)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (r) => _setRegion(context, r),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
