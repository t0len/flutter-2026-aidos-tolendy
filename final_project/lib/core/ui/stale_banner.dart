import 'package:flutter/material.dart';

import 'formatters.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, required this.onRetry});

  final DateTime? savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final saved = savedAt;
    final age = saved == null
        ? ''
        : ' · saved ${formatAge(saved, DateTime.now())}';
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: Text('Offline — showing the saved list$age'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
