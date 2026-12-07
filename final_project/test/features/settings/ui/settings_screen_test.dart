import 'package:dormcart/features/auth/data/fake_auth_repository.dart';
import 'package:dormcart/features/auth/state/auth_notifier.dart';
import 'package:dormcart/features/auth/state/auth_status.dart';
import 'package:dormcart/features/settings/data/prefs_settings_repository.dart';
import 'package:dormcart/features/settings/state/settings_notifier.dart';
import 'package:dormcart/features/settings/ui/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/memory_secure_store.dart';

void main() {
  late SettingsNotifier settings;
  late AuthNotifier auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsNotifier(
      PrefsSettingsRepository(await SharedPreferences.getInstance()),
    );
    auth = AuthNotifier(
      FakeAuthRepository(MemorySecureStore('t'), delay: Duration.zero),
    );
    await auth.restore();
  });

  Widget app() => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: auth),
    ],
    child: const MaterialApp(home: SettingsScreen()),
  );

  testWidgets('the dark mode switch changes and stores the setting', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();

    expect(settings.darkMode, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('dark_mode'), isTrue);
  });

  testWidgets('sign out asks first, then signs out', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(auth.status, AuthStatus.signedOut);
  });
}
