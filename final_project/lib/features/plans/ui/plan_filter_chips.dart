import 'package:flutter/material.dart';

import '../model/plan_filter.dart';

class PlanFilterChips extends StatelessWidget {
  const PlanFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PlanFilter selected;
  final ValueChanged<PlanFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        children: [
          for (final filter in PlanFilter.values)
            ChoiceChip(
              label: Text(filter.label),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
            ),
        ],
      ),
    );
  }
}
