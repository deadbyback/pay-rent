import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// [value] with the decimal separator of [locale], for example `142,371`
/// in Ukrainian. Digits are not grouped, so readings look like the meter.
String formatDecimal(Decimal value, String locale) {
  final separator = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  return value.toString().replaceAll('.', separator);
}

/// Consumption with an explicit sign, for example `+4.2`.
String formatUsage(Decimal value, String locale) {
  final text = formatDecimal(value, locale);
  return value < Decimal.zero ? text : '+$text';
}
