import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'error_message.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final (IconData icon, String label, VoidCallback? action) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, 'Retry', onRetry),
      UnauthorizedException() => (Icons.lock_outline, '', null),
      NotFoundException() => (
        Icons.search_off,
        'Go back',
        navigator.canPop() ? navigator.pop : onRetry,
      ),
      RequestException() => (Icons.error_outline, 'Retry', onRetry),
      ServerException() => (Icons.cloud_off, 'Retry', onRetry),
      BadResponseException() => (
        Icons.report_problem_outlined,
        'Retry',
        onRetry,
      ),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(errorMessage(error), textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: action, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}
