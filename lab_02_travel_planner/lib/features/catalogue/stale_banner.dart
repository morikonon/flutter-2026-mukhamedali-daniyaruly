import 'package:flutter/material.dart';

// Показывается только когда список взят из файла-кэша (fromCache == true).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: const Text('Offline · showing saved countries'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
