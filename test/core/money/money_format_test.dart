import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';

void main() {
  const amount = Money.minor(1938434);
  const nnbsp = ' ';

  test('formats English with a leading symbol', () {
    expect(MoneyFormat('en').format(amount), '₴19,384.34');
  });

  test('formats Ukrainian and Russian with narrow no-break spaces', () {
    const expected = '19${nnbsp}384,34$nnbsp₴';
    expect(MoneyFormat('uk').format(amount), expected);
    expect(MoneyFormat('ru').format(amount), expected);
  });

  test('formats Polish zloty with the symbol after the amount', () {
    expect(
      MoneyFormat('pl', currency: 'PLN').format(amount),
      '19${nnbsp}384,34${nnbsp}zł',
    );
    expect(MoneyFormat('pl', currency: 'PLN').symbol, 'zł');
    expect(MoneyFormat('en', currency: 'EUR').format(amount), '€19,384.34');
  });

  test('uses the active currency unless one is named', () {
    addTearDown(() => MoneyFormat.activeCurrency = 'UAH');
    MoneyFormat.activeCurrency = 'PLN';

    expect(MoneyFormat('en').format(amount), 'zł19,384.34');
    expect(MoneyFormat('pl').symbol, 'zł');
    expect(MoneyFormat('en', currency: 'UAH').format(amount), '₴19,384.34');
  });

  test('keeps kopiykas exact', () {
    expect(MoneyFormat('en').format(const Money.minor(5)), '₴0.05');
  });

  test('formats prices with 2 to 4 decimals', () {
    expect(MoneyFormat('en').formatPrice(Decimal.parse('4.32')), '₴4.32');
    expect(MoneyFormat('en').formatPrice(Decimal.parse('5')), '₴5.00');
    expect(
      MoneyFormat('uk').formatPrice(Decimal.parse('30.384')),
      '30,384$nnbsp₴',
    );
    expect(MoneyFormat('en').symbol, '₴');
  });
}
