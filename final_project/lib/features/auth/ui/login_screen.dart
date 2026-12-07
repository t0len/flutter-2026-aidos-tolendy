import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/app_info.dart';
import '../../../core/env.dart';
import '../../../core/ui/error_message.dart';
import '../data/fake_auth_repository.dart';
import '../state/auth_notifier.dart';
import 'login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final error = auth.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in to ${AppInfo.name}')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.shopping_cart_checkout, size: 64),
                const SizedBox(height: 16),
                if (auth.expired)
                  const Text(
                    'Your session has expired. Please sign in again.',
                    textAlign: TextAlign.center,
                  ),
                if (Env.useFakes)
                  const Text(
                    'Demo: ${FakeAuthRepository.username} / '
                    '${FakeAuthRepository.password}',
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                LoginForm(
                  loading: auth.loading,
                  onSubmit: (user, pass) =>
                      context.read<AuthNotifier>().login(user, pass),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorMessage(error),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
