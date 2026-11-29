import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';

void main() {
  group('Money', () {
    test('adds, subtracts and negates in minor units', () {
      const a = Money.minor(1050);
      const b = Money.minor(299);

      expect((a + b).minor, 1349);
      expect((a - b).minor, 751);
      expect((-a).minor, -1050);
      expect((b * 3).minor, 897);
    });

    test('compares amounts', () {
      expect(const Money.minor(1) > Money.zero, isTrue);
      expect(const Money.minor(-1) < Money.zero, isTrue);
      expect(const Money.minor(-1).isNegative, isTrue);
      expect(Money.zero.isZero, isTrue);
    });

    test('sums an iterable, zero when empty', () {
      expect(Money.sum(const []).minor, 0);
      expect(Money.sum(const [Money.minor(100), Money.minor(250)]).minor, 350);
    });
  });
}
