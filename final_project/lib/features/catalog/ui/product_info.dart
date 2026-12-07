import 'package:flutter/material.dart';

import '../../../core/ui/formatters.dart';
import '../model/product.dart';
import 'open_link.dart';

class ProductInfo extends StatelessWidget {
  const ProductInfo({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(product.title, style: text.headlineSmall),
        const SizedBox(height: 4),
        Text('${product.brand ?? 'No brand'} · ${product.category}'),
        const SizedBox(height: 12),
        Text(formatMoney(product.price), style: text.titleLarge),
        Text(
          '★ ${product.rating.toStringAsFixed(1)} · '
          '${product.inStock ? '${product.stock} in stock' : 'out of stock'}',
        ),
        const SizedBox(height: 12),
        Text(product.description),
        const SizedBox(height: 12),
        Text('Size: ${product.dimensions.label}'),
        Text('Volume: ${product.dimensions.volumeLitres.toStringAsFixed(1)} l'),
        const SizedBox(height: 12),
        Text('Reviews (${product.reviews.length})', style: text.titleMedium),
        for (final review in product.reviews)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${'★' * review.rating} ${review.reviewerName}'),
            subtitle: Text(review.comment),
            trailing: IconButton(
              tooltip: 'Email the reviewer',
              icon: const Icon(Icons.mail_outline),
              onPressed: () => openLink(
                context,
                Uri(scheme: 'mailto', path: review.reviewerEmail),
              ),
            ),
          ),
      ],
    );
  }
}
