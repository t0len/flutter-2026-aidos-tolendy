import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/catalog/state/catalog_notifier.dart';
import 'package:dormcart/features/catalog/ui/catalog_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'ServerException(503): the status is shown and Retry loads the list',
    (tester) async {
      final repo = FakeCatalogRepository(delay: Duration.zero)
        ..failure = const ServerException(503);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CatalogNotifier(repo),
          child: const MaterialApp(home: CatalogScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('503'), findsOneWidget);

      repo.failure = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Desk Lamp 1'), findsOneWidget);
      expect(find.textContaining('503'), findsNothing);
    },
  );

  testWidgets('offline with a cache: the stale banner is shown', (
    tester,
  ) async {
    final repo = FakeCatalogRepository(delay: Duration.zero)
      ..failure = const NoConnectionException()
      ..offlineCache = DateTime.now().subtract(const Duration(hours: 2));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CatalogNotifier(repo),
        child: const MaterialApp(home: CatalogScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('saved 2 h ago'), findsOneWidget);
  });
}
