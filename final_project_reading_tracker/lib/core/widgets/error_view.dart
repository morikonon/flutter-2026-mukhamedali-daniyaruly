import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/error_text.dart';

// Общий экран ошибки: у каждого подкласса своё действие (F10).
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onSignIn,
  });

  final ApiException error;
  final VoidCallback onRetry;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final (icon, label, action) = switch (error) {
      NoConnectionException() => (Icons.cloud_off, 'Retry', onRetry),
      ServerException() => (Icons.dns_outlined, 'Retry', onRetry),
      NotFoundException() when canPop => (
        Icons.search_off,
        'Go back',
        () => Navigator.of(context).pop(),
      ),
      NotFoundException() => (Icons.search_off, 'Retry', onRetry),
      UnauthorizedException() => (Icons.lock_outline, 'Sign in', onSignIn),
      BadResponseException() => (Icons.error_outline, 'Retry', onRetry),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(ErrorText.of(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: action, child: Text(label)),
          ],
        ),
      ),
    );
  }
}
