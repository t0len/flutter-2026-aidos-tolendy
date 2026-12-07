enum PlanPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const PlanPriority(this.label);

  final String label;

  static PlanPriority fromName(String name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    throw FormatException('field "priority": unknown value "$name"');
  }
}
