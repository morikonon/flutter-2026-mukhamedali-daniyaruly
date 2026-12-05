import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

// Первый запуск: что умеет приложение и одна кнопка дальше (F2).
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const _points = [
    (Icons.search, 'Find any book in the Open Library catalogue.'),
    (Icons.bookmarks, 'Keep your own shelf with pages read and reviews.'),
    (Icons.flag, 'Set a weekly goal and log what you read.'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.auto_stories, size: 72),
            const SizedBox(height: 16),
            Text(
              'KBTU Reading Tracker',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
            const SizedBox(height: 24),
            for (final (icon, line) in _points)
              ListTile(trailing: Icon(icon), title: Text(line)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<SettingsModel>().finishOnboarding(),
              child: const Text('Get started'),
            ),
          ],
        ),
      ),
    );
  }
}
