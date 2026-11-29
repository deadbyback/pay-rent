import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';

void main() {
  (String, String) cells(String value, int digits, int fraction) =>
      MeterDrum.cellsFor(
        Decimal.parse(value),
        digits: digits,
        fractionDigits: fraction,
      );

  test('pads whole digits with zeros and fills the red drums', () {
    expect(cells('142.371', 5, 3), ('00142', '371'));
    expect(cells('142.3', 5, 3), ('00142', '300'));
    expect(cells('18427', 5, 0), ('18427', ''));
  });

  test('shows every digit of a value larger than the drum', () {
    expect(cells('123456', 5, 0), ('123456', ''));
  });
}
