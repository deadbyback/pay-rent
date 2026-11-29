import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';

/// Parses an amount typed by the user, such as `1 200,50` or, with
/// [allowNegative], `-500`. Returns `null` for malformed input or more
/// than two decimal places.
Money? parseMoneyInput(String input, {bool allowNegative = false}) {
  var text = input.trim();
  final negative = text.startsWith('-') || text.startsWith('−');
  if (negative) {
    if (!allowNegative) return null;
    text = text.substring(1);
  }
  final value = parseDecimalInput(text);
  if (value == null || value.scale > 2) return null;
  final minor = (value * Decimal.fromInt(100)).toBigInt().toInt();
  return Money.minor(negative ? -minor : minor);
}

/// [money] as an editable string, for example `-500.00` or `-500,00`.
String moneyInputText(Money money, {String decimalSeparator = '.'}) {
  final minor = money.minor.abs();
  return '${money.isNegative ? '-' : ''}${minor ~/ 100}$decimalSeparator'
      '${(minor % 100).toString().padLeft(2, '0')}';
}
