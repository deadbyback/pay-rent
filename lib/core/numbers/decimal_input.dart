import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';

final _number = RegExp(r'^\d+([.,]\d*)?$');

/// Parses a non-negative number typed by the user.
///
/// Accepts a comma or a dot as the decimal separator, since both are
/// common on Ukrainian and English keyboards, and ignores spaces.
/// Returns `null` for empty or malformed input.
Decimal? parseDecimalInput(String input) {
  final text = input.replaceAll(RegExp(r'\s'), '');
  if (!_number.hasMatch(text)) return null;
  final normalized = text.replaceAll(',', '.');
  return Decimal.parse(
    normalized.endsWith('.')
        ? normalized.substring(0, normalized.length - 1)
        : normalized,
  );
}

/// Keeps only characters that can form a number typed by the user.
final decimalInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'[\d.,]'),
);

/// Digits only, for counts such as residents.
final TextInputFormatter integerInputFormatter =
    FilteringTextInputFormatter.digitsOnly;
