import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_notifier.dart';
import '../state/auth_status.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.child, this.onSignedOut});

  final Widget child;

  final VoidCallback? onSignedOut;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthNotifier _auth;
  late AuthStatus _last;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthNotifier>();
    _last = _auth.status;
    _auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final now = _auth.status;
    if (_last == AuthStatus.signedIn && now == AuthStatus.signedOut) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      widget.onSignedOut?.call();
    }
    _last = now;
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthNotifier, AuthStatus>((a) => a.status);
    return switch (status) {
      AuthStatus.signedIn => widget.child,
      AuthStatus.signedOut => const LoginScreen(),
    };
  }
}
