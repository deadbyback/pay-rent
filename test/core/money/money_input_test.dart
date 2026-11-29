import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_input.dart';

void main() {
  test('parses amounts with a comma or a dot', () {
    expect(parseMoneyInput('1 200,5'), const Money.minor(120050));
    expect(parseMoneyInput('0.05'), const Money.minor(5));
  });

  test('accepts a minus only when allowed', () {
    expect(parseMoneyInput('-500'), isNull);
    expect(
      parseMoneyInput('-500', allowNegative: true),
      const Money.minor(-50000),
    );
    expect(
      parseMoneyInput('−1,25', allowNegative: true),
      const Money.minor(-125),
    );
  });

  test('rejects more than two decimals and malformed input', () {
    expect(parseMoneyInput('1.234'), isNull);
    expect(parseMoneyInput('abc'), isNull);
    expect(parseMoneyInput(''), isNull);
  });

  test('formats amounts for editing', () {
    expect(moneyInputText(const Money.minor(-50000)), '-500.00');
    expect(
      moneyInputText(const Money.minor(120005), decimalSeparator: ','),
      '1200,05',
    );
  });
}
