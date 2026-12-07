import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/plans/data/fake_plan_repository.dart';
import 'package:dormcart/features/plans/state/plans_notifier.dart';
import 'package:dormcart/features/plans/ui/plans_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget screenWith(FakePlanRepository repo, {VoidCallback? onBrowse}) =>
    ChangeNotifierProvider(
      create: (_) =>
          PlansNotifier(repo, FakeCatalogRepository(delay: Duration.zero)),
      child: MaterialApp(
        home: PlansScreen(onBrowseCatalogue: onBrowse ?? () {}),
      ),
    );

void main() {
  testWidgets('empty plan offers the catalogue', (tester) async {
    var browsed = false;
    await tester.pumpWidget(
      screenWith(
        FakePlanRepository(seed: const [], delay: Duration.zero),
        onBrowse: () => browsed = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Browse the catalogue'));
    expect(browsed, isTrue);
  });

  testWidgets('offline → offline view; Retry restores the list', (
    tester,
  ) async {
    final repo = FakePlanRepository(delay: Duration.zero)
      ..failure = const NoConnectionException();
    await tester.pumpWidget(screenWith(repo));
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Kettle 1'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the item', (tester) async {
    await tester.pumpWidget(
      screenWith(FakePlanRepository(delay: Duration.zero)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete from your plan?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(3));
  });
}
