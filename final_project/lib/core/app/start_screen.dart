import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/ui/auth_gate.dart';
import '../../features/catalog/state/catalog_notifier.dart';
import '../../features/plans/state/plans_notifier.dart';
import '../../features/settings/state/settings_notifier.dart';
import '../../features/settings/ui/onboarding_screen.dart';
import 'home_screen.dart';

/// Onboarding on the first launch, then the auth gate in front of the app.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final seen = context.select<SettingsNotifier, bool>(
      (s) => s.settings.onboardingSeen,
    );
    if (!seen) return const OnboardingScreen();
    return AuthGate(
      onSignedOut: () {
        context.read<CatalogNotifier>().clear();
        context.read<PlansNotifier>().clear();
      },
      child: const HomeScreen(),
    );
  }
}
