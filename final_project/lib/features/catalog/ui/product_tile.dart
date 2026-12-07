import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../../../core/ui/formatters.dart';
import '../model/product.dart';
import 'product_thumb.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ProductThumb(url: product.thumbnail),
        title: Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${product.category} · ★ ${product.rating.toStringAsFixed(1)}'
          '${product.inStock ? '' : ' · out of stock'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(formatMoney(product.price)),
        onTap: () =>
            Navigator.of(context)
                .pushNamed(Routes.productDetail, arguments: product),
      ),
    );
  }
}
