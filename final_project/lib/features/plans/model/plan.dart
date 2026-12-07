import '../../../core/api/json_field.dart';
import 'plan_priority.dart';

class Plan {
  const Plan({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.quantity,
    required this.priority,
    required this.dueDate,
    required this.bought,
    this.note,
  });

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
    id: readField<String>(json, 'id'),
    productId: readField<num>(json, 'productId').toInt(),
    productTitle: readField<String>(json, 'productTitle'),
    quantity: readField<num>(json, 'quantity').toInt(),
    priority: PlanPriority.fromName(readField<String>(json, 'priority')),
    dueDate: readDate(json, 'dueDate'),
    bought: readField<bool>(json, 'bought'),
    note: readField<String?>(json, 'note'),
  );

  factory Plan.draft({required int productId, required String productTitle}) =>
      Plan(
        id: '',
        productId: productId,
        productTitle: productTitle,
        quantity: 1,
        priority: PlanPriority.medium,
        dueDate: DateTime.now(),
        bought: false,
      );

  final String id;
  final int productId;
  final String productTitle;
  final int quantity;
  final PlanPriority priority;
  final DateTime dueDate;
  final bool bought;
  final String? note;

  int daysLeft(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  bool isOverdue(DateTime now) => !bought && daysLeft(now) < 0;

  Plan copyWith({
    String? id,
    int? quantity,
    PlanPriority? priority,
    DateTime? dueDate,
    bool? bought,
    String? note,
  }) => Plan(
    id: id ?? this.id,
    productId: productId,
    productTitle: productTitle,
    quantity: quantity ?? this.quantity,
    priority: priority ?? this.priority,
    dueDate: dueDate ?? this.dueDate,
    bought: bought ?? this.bought,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'productTitle': productTitle,
    'quantity': quantity,
    'priority': priority.name,
    'dueDate': dueDate.toIso8601String(),
    'bought': bought,
    'note': note,
  };
}
