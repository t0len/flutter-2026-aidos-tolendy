import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../model/plan_filter.dart';
import '../state/plans_notifier.dart';
import 'plan_filter_chips.dart';
import 'plan_tile.dart';
import 'plan_totals_bar.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key, required this.onBrowseCatalogue});

  final VoidCallback onBrowseCatalogue;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  @override
  void initState() {
    super.initState();
    final plans = context.read<PlansNotifier>();
    // After the first frame: load() notifies at once, which is not allowed
    // while the tree is still being built.
    if (!plans.loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => plans.load());
    }
  }

  Widget _body(PlansNotifier plans) {
    final error = plans.error;
    final visible = plans.visible;
    if (plans.loading && !plans.loaded) return const LoadingView();
    if (error != null) return ErrorView(error: error, onRetry: plans.load);
    if (plans.lines.isEmpty) {
      return EmptyView(
        icon: Icons.shopping_basket_outlined,
        message: 'Your plan is empty. Pick what your room needs.',
        actionLabel: 'Browse the catalogue',
        onAction: widget.onBrowseCatalogue,
      );
    }
    if (visible.isEmpty) {
      return EmptyView(
        icon: Icons.filter_alt_off,
        message: 'Nothing under "${plans.filter.label}".',
        actionLabel: 'Show all',
        onAction: () => plans.setFilter(PlanFilter.all),
      );
    }
    return RefreshIndicator(
      onRefresh: plans.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: visible.length,
        itemBuilder: (_, i) => PlanTile(line: visible[i], busy: plans.busy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<PlansNotifier>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My plan'),
        bottom: plans.busy || (plans.loading && plans.loaded)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlanFilterChips(selected: plans.filter, onSelected: plans.setFilter),
          if (plans.error == null) const PlanTotalsBar(),
          Expanded(child: _body(plans)),
        ],
      ),
    );
  }
}
