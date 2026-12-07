import 'package:dormcart/features/auth/data/fake_auth_repository.dart';
import 'package:dormcart/features/auth/state/auth_notifier.dart';
import 'package:dormcart/features/auth/ui/auth_gate.dart';
import 'package:dormcart/features/auth/ui/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../helpers/memory_secure_store.dart';

Future<AuthNotifier> pumpGate(
  WidgetTester tester,
  MemorySecureStore store,
) async {
  final auth = AuthNotifier(FakeAuthRepository(store, delay: Duration.zero));
  await auth.restore();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: auth,
      child: const MaterialApp(home: AuthGate(child: Text('HOME'))),
    ),
  );
  return auth;
}

void main() {
  testWidgets('no token → login; valid credentials → the app', (tester) async {
    await pumpGate(tester, MemorySecureStore());
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-username')), 'student');
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'student123',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('empty fields show errors beside them and send nothing', (
    tester,
  ) async {
    final auth = await pumpGate(tester, MemorySecureStore());
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(auth.loading, isFalse);
  });

  testWidgets('a token → the app; a 401 → back to login with a message', (
    tester,
  ) async {
    final auth = await pumpGate(tester, MemorySecureStore('stored'));
    expect(find.text('HOME'), findsOneWidget);

    await auth.sessionExpired();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('session has expired'), findsOneWidget);
  });
}
