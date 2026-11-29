import 'package:decimal/decimal.dart';

/// Limits of the drum layout a user can configure.
abstract final class MeterLimits {
  static const minDigits = 1;
  static const maxDigits = 9;
  static const maxFractionDigits = 4;
  static const maxSerialLength = 40;
}

/// Why a reading cannot be shown on a meter face.
enum ReadingError {
  /// Below zero.
  negative,

  /// More whole digits than the meter has drums.
  tooManyDigits,

  /// More decimal places than the meter has red drums.
  tooManyFractionDigits,
}

/// Checks that [value] fits a meter face with [digits] whole drums and
/// [fractionDigits] fractional drums. Returns `null` when it fits.
ReadingError? validateReading(
  Decimal value, {
  required int digits,
  required int fractionDigits,
}) {
  if (value < Decimal.zero) return ReadingError.negative;
  if (value.scale > fractionDigits) return ReadingError.tooManyFractionDigits;
  final whole = value.truncate().toBigInt();
  if (whole.toString().length > digits) return ReadingError.tooManyDigits;
  return null;
}
