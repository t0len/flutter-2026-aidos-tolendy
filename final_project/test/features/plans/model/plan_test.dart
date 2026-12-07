import 'package:dormcart/features/plans/model/plan.dart';
import 'package:dormcart/features/plans/model/plan_priority.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> planJson() => {
  'id': '7',
  'productId': 3,
  'productTitle': 'Kettle',
  'quantity': 2,
  'priority': 'high',
  'dueDate': '2027-01-15T00:00:00.000',
  'bought': false,
  'note': null,
};

void main() {
  test('fromJson reads every field; note is nullable', () {
    final plan = Plan.fromJson(planJson());
    expect(plan.id, '7');
    expect(plan.priority, PlanPriority.high);
    expect(plan.dueDate, DateTime(2027, 1, 15));
    expect(plan.note, isNull);
  });

  test('toJson round-trips', () {
    final plan = Plan.fromJson(planJson());
    expect(Plan.fromJson(plan.toJson()).toJson(), plan.toJson());
  });

  test('a wrong type or an unknown priority names the field', () {
    expect(
      () => Plan.fromJson(planJson()..['quantity'] = 'two'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'm',
          contains('quantity'),
        ),
      ),
    );
    expect(
      () => Plan.fromJson(planJson()..['priority'] = 'urgent'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'm',
          contains('priority'),
        ),
      ),
    );
  });

  test('daysLeft and isOverdue are derived from the due date', () {
    final plan = Plan.fromJson(planJson());
    expect(plan.daysLeft(DateTime(2027, 1, 10, 23)), 5);
    expect(plan.isOverdue(DateTime(2027, 1, 16)), isTrue);
    expect(
      plan.copyWith(bought: true).isOverdue(DateTime(2027, 1, 16)),
      isFalse,
    );
  });
}
