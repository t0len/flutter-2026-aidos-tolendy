import 'package:dormcart/features/plans/ui/plan_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quantity must be a whole number from 1 to 99', () {
    expect(validateQuantity('2'), isNull);
    expect(validateQuantity(''), isNotNull);
    expect(validateQuantity('0'), isNotNull);
    expect(validateQuantity('1.5'), isNotNull);
    expect(validateQuantity('100'), isNotNull);
  });

  test('a new plan cannot be due in the past; an edited one may be', () {
    final now = DateTime(2026, 12, 6, 15);
    expect(validateDueDate(null, isNew: true, now: now), isNotNull);
    expect(
      validateDueDate(DateTime(2026, 12, 6), isNew: true, now: now),
      isNull,
    );
    expect(
      validateDueDate(DateTime(2026, 12, 5), isNew: true, now: now),
      isNotNull,
    );
    expect(
      validateDueDate(DateTime(2026, 12, 5), isNew: false, now: now),
      isNull,
    );
  });
}
