import 'package:dormcart/core/app/dorm_cart_app.dart';
import 'package:dormcart/features/auth/data/fake_auth_repository.dart';
import 'package:dormcart/features/auth/state/auth_notifier.dart';
import 'package:dormcart/features/catalog/data/catalog_repository.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/catalog/state/catalog_notifier.dart';
import 'package:dormcart/features/plans/data/fake_plan_repository.dart';
import 'package:dormcart/features/plans/state/plans_notifier.dart';
import 'package:dormcart/features/settings/data/prefs_settings_repository.dart';
import 'package:dormcart/features/settings/state/settings_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/memory_secure_store.dart';

Future<Widget> fakeApp() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsNotifier(PrefsSettingsRepository(prefs));
  final catalogRepo = FakeCatalogRepository(delay: Duration.zero);
  final auth = AuthNotifier(
    FakeAuthRepository(MemorySecureStore(), delay: Duration.zero),
  );
  await auth.restore();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: auth),
      Provider<CatalogRepository>.value(value: catalogRepo),
      ChangeNotifierProvider(create: (_) => CatalogNotifier(catalogRepo)),
      ChangeNotifierProvider(
        create: (_) => PlansNotifier(
          FakePlanRepository(delay: Duration.zero),
          catalogRepo,
        ),
      ),
    ],
    child: const DormCartApp(),
  );
}

void main() {
  testWidgets('main flow: onboarding → login → product → add to plan', (
    tester,
  ) async {
    await tester.pumpWidget(await fakeApp());
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-username')), 'student');
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'student123',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pillow 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my plan'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('plan-save')));
    await tester.pumpAndSettle();
    expect(find.text('Pick a date'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plan-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-save')));
    await tester.pumpAndSettle();

    expect(find.text('Pillow 1 added to your plan'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('My plan'));
    await tester.pumpAndSettle();
    expect(find.text('Pillow 1'), findsOneWidget);
  });
}
