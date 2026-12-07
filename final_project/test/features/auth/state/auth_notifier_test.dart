import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/auth/data/fake_auth_repository.dart';
import 'package:dormcart/features/auth/state/auth_notifier.dart';
import 'package:dormcart/features/auth/state/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/memory_secure_store.dart';

void main() {
  late MemorySecureStore store;
  late AuthNotifier auth;

  setUp(() {
    store = MemorySecureStore();
    auth = AuthNotifier(FakeAuthRepository(store, delay: Duration.zero));
  });

  test('login puts the token in secure storage; sign out removes it', () async {
    await auth.login('student', 'student123');
    expect(auth.status, AuthStatus.signedIn);
    expect(await store.readToken(), isNotNull);

    await auth.signOut();
    expect(auth.status, AuthStatus.signedOut);
    expect(await store.readToken(), isNull);
  });

  test('wrong password → the server error, still signed out', () async {
    await auth.login('student', 'nope');
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.error, isA<RequestException>());
    expect(auth.loading, isFalse);
  });

  test('a stored token opens the app signed in after a restart', () async {
    await store.writeToken('t');
    final restarted = AuthNotifier(
      FakeAuthRepository(store, delay: Duration.zero),
    );
    await restarted.restore();
    expect(restarted.status, AuthStatus.signedIn);
  });

  test('sessionExpired (a 401) signs out and marks expired', () async {
    await auth.login('student', 'student123');
    await auth.sessionExpired();
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.expired, isTrue);
  });
}
