import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/catalog/state/catalog_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeCatalogRepository repo;

  setUp(() => repo = FakeCatalogRepository(delay: Duration.zero));

  test('load gives the first page, loadMore appends the next', () async {
    final catalog = CatalogNotifier(repo);

    await catalog.load();
    expect(catalog.items, hasLength(20));
    expect(catalog.hasMore, isTrue);

    await catalog.loadMore();
    expect(catalog.items, hasLength(40));
    expect(catalog.items[20].id, 21);
  });

  test('NoConnection without a cache → error, no items', () async {
    repo.failure = const NoConnectionException();
    final catalog = CatalogNotifier(repo);

    await catalog.load();

    expect(catalog.error, isA<NoConnectionException>());
    expect(catalog.items, isEmpty);
  });

  test('NoConnection with a cache → items and the stale flag', () async {
    repo
      ..failure = const NoConnectionException()
      ..offlineCache = DateTime(2026, 12, 1);
    final catalog = CatalogNotifier(repo);

    await catalog.load();

    expect(catalog.stale, isTrue);
    expect(catalog.items, isNotEmpty);
    expect(catalog.savedAt, DateTime(2026, 12, 1));
  });

  test('401 calls onUnauthorized (back to login)', () async {
    var called = false;
    repo.failure = const UnauthorizedException();
    final catalog = CatalogNotifier(repo, onUnauthorized: () => called = true);

    await catalog.load();

    expect(called, isTrue);
  });

  test('typing fast sends one search request (debounce)', () async {
    final catalog = CatalogNotifier(
      repo,
      debounce: const Duration(milliseconds: 20),
    );
    catalog
      ..search('k')
      ..search('ke')
      ..search('kettle');
    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(repo.requests, 1);
    expect(catalog.query, 'kettle');
    expect(catalog.items.every((p) => p.title.startsWith('Kettle')), isTrue);
  });
}
