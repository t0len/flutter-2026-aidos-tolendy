import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/catalog/state/product_detail_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final first = FakeCatalogRepository.products.first;

  test('refresh replaces the product; 404 becomes the error', () async {
    final repo = FakeCatalogRepository(delay: Duration.zero);
    final detail = ProductDetailNotifier(repo, first);

    await detail.refresh();
    expect(detail.product.id, first.id);
    expect(detail.error, isNull);

    repo.failure = const NotFoundException('/products/1');
    await detail.refresh();
    expect(detail.error, isA<NotFoundException>());
  });

  test(
    'leaving the screen mid-flight does not notify a disposed notifier',
    () async {
      final repo = FakeCatalogRepository(
        delay: const Duration(milliseconds: 20),
      );
      final detail = ProductDetailNotifier(repo, first);

      final inFlight = detail.refresh();
      detail.dispose();

      await expectLater(inFlight, completes);
    },
  );
}
