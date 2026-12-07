import '../../../core/api/json_field.dart';
import 'product.dart';

class ProductPage {
  const ProductPage({
    required this.items,
    required this.total,
    required this.skip,
  });

  factory ProductPage.fromJson(Map<String, dynamic> json) => ProductPage(
    items: [
      for (final p in readObjectList(json['products'], 'field "products"'))
        Product.fromJson(p),
    ],
    total: readField<num>(json, 'total').toInt(),
    skip: readField<num>(json, 'skip').toInt(),
  );

  final List<Product> items;
  final int total;
  final int skip;

  bool get hasMore => skip + items.length < total;

  Map<String, dynamic> toJson() => {
    'products': [for (final p in items) p.toJson()],
    'total': total,
    'skip': skip,
    'limit': items.length,
  };
}
