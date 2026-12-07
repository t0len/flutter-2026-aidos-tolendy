import 'package:flutter/material.dart';

import '../../../core/app/app_info.dart';
import '../model/product.dart';
import 'product_tile.dart';

class CatalogList extends StatelessWidget {
  const CatalogList({
    super.key,
    required this.items,
    required this.loadingMore,
    required this.onNearEnd,
    required this.onRefresh,
  });

  final List<Product> items;
  final bool loadingMore;
  final VoidCallback onNearEnd;
  final Future<void> Function() onRefresh;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 400) onNearEnd();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final footer = loadingMore
        ? const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        : const SizedBox(height: 16);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AppInfo.wideBreakpoint) {
              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length + 1,
                itemBuilder: (_, i) =>
                    i == items.length ? footer : ProductTile(product: items[i]),
              );
            }
            final tileHeight = MediaQuery.textScalerOf(context).scale(96);
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(8),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 400,
                      mainAxisExtent: tileHeight,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => ProductTile(product: items[i]),
                  ),
                ),
                SliverToBoxAdapter(child: footer),
              ],
            );
          },
        ),
      ),
    );
  }
}
