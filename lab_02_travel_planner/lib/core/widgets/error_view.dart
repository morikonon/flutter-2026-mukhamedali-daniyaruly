import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  // Без default: новый подкласс ApiException ломает компиляцию здесь, а не у пользователя.
  static String messageFor(ApiException e) => switch (e) {
    NoConnectionException() => 'Offline: no connection and nothing saved yet.',
    ServerException(:final status) => 'Server error ($status). Try again.',
    NotFoundException() => 'Not found on the server.',
    UnauthorizedException() => 'Your session expired. Please sign in again.',
    ClientErrorException(:final status) => 'Request rejected ($status).',
    BadResponseException() => 'Unexpected response from the server.',
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(messageFor(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
