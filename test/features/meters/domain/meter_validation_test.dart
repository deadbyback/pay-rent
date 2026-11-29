import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';

void main() {
  ReadingError? check(String value, {int digits = 5, int fraction = 3}) =>
      validateReading(
        Decimal.parse(value),
        digits: digits,
        fractionDigits: fraction,
      );

  test('accepts readings that fit the drums', () {
    expect(check('0'), isNull);
    expect(check('142.371'), isNull);
    expect(check('99999.999'), isNull);
    expect(check('18427', fraction: 0), isNull);
  });

  test('rejects negative readings', () {
    expect(check('-1'), ReadingError.negative);
  });

  test('rejects more whole digits than drums', () {
    expect(check('100000'), ReadingError.tooManyDigits);
    expect(check('1000', digits: 3), ReadingError.tooManyDigits);
  });

  test('rejects more decimals than red drums', () {
    expect(check('1.2345'), ReadingError.tooManyFractionDigits);
    expect(check('18427.5', fraction: 0), ReadingError.tooManyFractionDigits);
  });
}
