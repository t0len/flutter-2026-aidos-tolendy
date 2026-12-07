import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/routes.dart';
import '../../../core/ui/error_view.dart';
import '../model/product.dart';
import '../state/product_detail_notifier.dart';
import 'open_link.dart';
import 'product_detail_body.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  Future<void> _addToPlan(BuildContext context, Product product) async {
    final saved = await Navigator.of(context)
        .pushNamed(Routes.planForm, arguments: product);
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.title} added to your plan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<ProductDetailNotifier>();
    final product = detail.product;
    final error = detail.error;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Open in browser',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => openLink(
              context,
              Uri.https(Env.catalogHost, '/products/${product.id}'),
            ),
          ),
        ],
        bottom: detail.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      floatingActionButton: error is NotFoundException
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addToPlan(context, product),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to my plan'),
            ),
      body: error is NotFoundException
          ? ErrorView(error: error, onRetry: detail.refresh)
          : ProductDetailBody(product: product, error: error),
    );
  }
}
