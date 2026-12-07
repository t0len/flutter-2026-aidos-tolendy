import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/formatters.dart';
import '../state/plans_notifier.dart';

/// The two totals from the join. `select` so this small bar rebuilds only
/// when a total changes — not when the filter or the busy flag does.
class PlanTotalsBar extends StatelessWidget {
  const PlanTotalsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final toBuy = context.select<PlansNotifier, double>((p) => p.totalToBuy);
    final bought = context.select<PlansNotifier, double>((p) => p.totalBought);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          Text(
            'To spend: ${formatMoney(toBuy)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('Spent: ${formatMoney(bought)}'),
        ],
      ),
    );
  }
}
