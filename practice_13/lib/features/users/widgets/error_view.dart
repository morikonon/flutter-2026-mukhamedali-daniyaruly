import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch (error) {
      NoConnectionException() => 'No connection',
      ServerException(:final status) => 'Server error ($status)',
      NotFoundException() => 'Not found',
      UnauthorizedException() => 'Please sign in again',
      BadResponseException() => 'Unexpected response — please report it',
    };
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
