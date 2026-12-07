import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/app_info.dart';
import '../state/settings_notifier.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const _steps = [
    (Icons.search, 'Find it', 'Search the catalogue for what your room needs.'),
    (
      Icons.playlist_add,
      'Plan it',
      'Add items with a quantity, a priority and a date.',
    ),
    (
      Icons.savings_outlined,
      'Count it',
      'See how much is left to spend and tick what you bought.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(Icons.shopping_cart_checkout, size: 72),
                const SizedBox(height: 12),
                Text(
                  'Welcome to ${AppInfo.name}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                for (final (icon, title, text) in _steps)
                  ListTile(
                    leading: Icon(icon),
                    title: Text(title),
                    subtitle: Text(text),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () =>
                      context.read<SettingsNotifier>().completeOnboarding(),
                  child: const Text('Get started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
