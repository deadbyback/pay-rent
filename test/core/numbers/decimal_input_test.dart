import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';

void main() {
  group('parseDecimalInput', () {
    const valid = {
      '142.371': '142.371',
      '142,371': '142.371',
      ' 18 427 ': '18427',
      '0': '0',
      '54.': '54',
      '007.10': '7.1',
    };
    for (final MapEntry(key: input, value: expected) in valid.entries) {
      test('reads "$input"', () {
        expect(parseDecimalInput(input), Decimal.parse(expected));
      });
    }

    for (final input in ['', ' ', '-1', '1.2.3', '1,2,3', 'abc', '.5']) {
      test('rejects "$input"', () {
        expect(parseDecimalInput(input), isNull);
      });
    }
  });
}
