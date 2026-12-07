import '../../catalog/model/product.dart';
import 'plan.dart';

class PlanLine {
  const PlanLine(this.plan, this.product);

  final Plan plan;
  final Product? product;

  double? get unitPrice => product?.price;

  double get total => (product?.price ?? 0) * plan.quantity;

  static List<PlanLine> join(List<Plan> plans, Map<int, Product> products) => [
    for (final plan in plans) PlanLine(plan, products[plan.productId]),
  ];
}
