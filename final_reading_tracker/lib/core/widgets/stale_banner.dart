import 'package:flutter/material.dart';

// Баннер «данные устарели»: показываем только когда список пришёл из кэша или не обновился.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: Text(message),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
