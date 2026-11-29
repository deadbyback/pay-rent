import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';

/// Tariffs are published with up to 3 decimal places (30.384 ₴/m³); one
/// more leaves room for prices computed from VAT-exclusive rates.
const maxPriceScale = 4;

/// Parses a price typed by the user, such as `4,32`. Returns `null` for
/// malformed input or more than [maxPriceScale] decimal places.
Decimal? parsePriceInput(String input) {
  final value = parseDecimalInput(input);
  if (value == null || value.scale > maxPriceScale) return null;
  return value;
}
