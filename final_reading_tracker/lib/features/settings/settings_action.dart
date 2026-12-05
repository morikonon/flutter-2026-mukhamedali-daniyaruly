import 'package:flutter/material.dart';

import '../../core/routes.dart';

// Шестерёнка в AppBar каждой вкладки.
class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Settings',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => Navigator.pushNamed(context, Routes.settings),
  );
}
