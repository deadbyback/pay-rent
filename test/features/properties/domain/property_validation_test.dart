import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/properties/domain/property_validation.dart';

void main() {
  AreaError? check(String value) => validateArea(Decimal.parse(value));

  test('accepts plausible areas', () {
    expect(check('54.3'), isNull);
    expect(check('0.01'), isNull);
    expect(check('10000'), isNull);
  });

  test('rejects zero, huge and over-precise areas', () {
    expect(check('0'), AreaError.notPositive);
    expect(check('10000.01'), AreaError.tooLarge);
    expect(check('54.333'), AreaError.tooPrecise);
  });
}
