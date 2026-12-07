import 'package:dormcart/core/ui/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatAge picks the right unit', () {
    final now = DateTime(2026, 12, 6, 12);
    expect(
      formatAge(now.subtract(const Duration(seconds: 20)), now),
      'just now',
    );
    expect(
      formatAge(now.subtract(const Duration(minutes: 5)), now),
      '5 min ago',
    );
    expect(formatAge(now.subtract(const Duration(hours: 2)), now), '2 h ago');
    expect(formatAge(now.subtract(const Duration(days: 3)), now), '3 d ago');
  });

  test('formatMoney and formatDate', () {
    expect(formatMoney(5), r'$5.00');
    expect(formatDate(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
