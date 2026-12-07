import 'plan.dart';

enum PlanFilter {
  all('All'),
  toBuy('To buy'),
  bought('Bought');

  const PlanFilter(this.label);

  final String label;

  bool matches(Plan plan) => switch (this) {
    PlanFilter.all => true,
    PlanFilter.toBuy => !plan.bought,
    PlanFilter.bought => plan.bought,
  };

  static PlanFilter fromName(String? name) {
    for (final f in values) {
      if (f.name == name) return f;
    }
    return PlanFilter.all;
  }
}
