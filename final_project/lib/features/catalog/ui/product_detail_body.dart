import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/app/app_info.dart';
import '../../../core/ui/error_message.dart';
import '../model/product.dart';
import 'product_info.dart';
import 'product_thumb.dart';

class ProductDetailBody extends StatelessWidget {
  const ProductDetailBody({
    super.key,
    required this.product,
    required this.error,
  });

  final Product product;
  final ApiException? error;

  @override
  Widget build(BuildContext context) {
    final problem = error;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppInfo.wideBreakpoint;
        final image = ProductThumb(
          url: product.thumbnail,
          size: wide ? 260 : 180,
        );
        final info = ProductInfo(product: product);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Showing saved data. ${errorMessage(problem)}'),
                ),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    image,
                    const SizedBox(width: 24),
                    Expanded(child: info),
                  ],
                )
              else ...[
                Center(child: image),
                const SizedBox(height: 16),
                info,
              ],
            ],
          ),
        );
      },
    );
  }
}
