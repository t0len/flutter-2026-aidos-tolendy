import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../../../core/ui/stale_banner.dart';
import '../state/catalog_notifier.dart';
import 'catalog_list.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final catalog = context.read<CatalogNotifier>();
    _search.text = catalog.query;
    // After the first frame: load() notifies at once, which is not allowed
    // while the tree is still being built.
    if (!catalog.loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => catalog.load());
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<CatalogNotifier>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogNotifier>();
    final error = catalog.error;
    final Widget body;
    if (catalog.loading && catalog.items.isEmpty) {
      body = const LoadingView();
    } else if (error != null && catalog.items.isEmpty) {
      body = ErrorView(error: error, onRetry: catalog.load);
    } else if (catalog.items.isEmpty) {
      body = EmptyView(
        icon: Icons.search_off,
        message: 'Nothing matches "${catalog.query}".',
        actionLabel: 'Clear search',
        onAction: _clearSearch,
      );
    } else {
      body = CatalogList(
        items: catalog.items,
        loadingMore: catalog.loadingMore,
        onNearEnd: catalog.loadMore,
        onRefresh: catalog.load,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search a lamp, a kettle…',
              ),
              textInputAction: TextInputAction.search,
              onChanged: catalog.search,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (catalog.stale)
            StaleBanner(savedAt: catalog.savedAt, onRetry: catalog.load),
          Expanded(child: body),
        ],
      ),
    );
  }
}
