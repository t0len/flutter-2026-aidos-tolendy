import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/plans/model/plan.dart';
import 'package:dormcart/features/plans/model/plan_line.dart';
import 'package:flutter_test/flutter_test.dart';

import 'plan_test.dart';

void main() {
  test(
    'join puts the catalogue product inside each plan; total = price × qty',
    () {
      final product = FakeCatalogRepository.products[2];
      final plan = Plan.fromJson(planJson());

      final lines = PlanLine.join([plan], {product.id: product});

      expect(lines.single.product, same(product));
      expect(lines.single.total, product.price * 2);
    },
  );

  test('an unknown product gives no price and a zero total', () {
    final plan = Plan.fromJson(planJson());
    final line = PlanLine.join([plan], const {}).single;
    expect(line.unitPrice, isNull);
    expect(line.total, 0);
  });
}
