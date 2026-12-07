import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../../../core/ui/error_message.dart';
import '../../../core/ui/formatters.dart';
import '../model/plan_line.dart';
import '../state/plans_notifier.dart';
import 'confirm_delete.dart';

class PlanTile extends StatelessWidget {
  const PlanTile({super.key, required this.line, required this.busy});

  final PlanLine line;
  final bool busy;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final plans = context.read<PlansNotifier>();
    if (!await confirmDelete(context, line.plan.productTitle)) return;
    if (!context.mounted) return;
    await _run(context, () => plans.delete(line.plan));
  }

  @override
  Widget build(BuildContext context) {
    final plan = line.plan;
    final price = line.unitPrice;
    final overdue = plan.isOverdue(DateTime.now());
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: plan.bought,
          onChanged: busy
              ? null
              : (_) => _run(
                  context,
                  () => context.read<PlansNotifier>().toggleBought(plan),
                ),
        ),
        title: Text(
          plan.productTitle,
          style: plan.bought
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(
          '${plan.quantity} × ${price == null ? '—' : formatMoney(price)}'
          ' · ${plan.priority.label} · by ${formatDate(plan.dueDate)}'
          '${overdue ? ' · overdue' : ''}',
        ),
        trailing: IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: busy ? null : () => _delete(context),
        ),
        onTap: () =>
            Navigator.of(context).pushNamed(Routes.planForm, arguments: plan),
      ),
    );
  }
}
