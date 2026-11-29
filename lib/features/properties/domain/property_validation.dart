import 'package:decimal/decimal.dart';

abstract final class PropertyLimits {
  static const maxNameLength = 100;
  static const maxAddressLength = 200;
  static const minResidents = 1;
  static const maxResidents = 20;
  static const maxAreaFractionDigits = 2;
  static final maxArea = Decimal.fromInt(10000);
}

/// Why an area value is not accepted.
enum AreaError {
  /// Zero or below.
  notPositive,

  /// Larger than [PropertyLimits.maxArea].
  tooLarge,

  /// More decimal places than [PropertyLimits.maxAreaFractionDigits].
  tooPrecise,
}

/// Returns `null` when [area] is a plausible floor area in m².
AreaError? validateArea(Decimal area) {
  if (area <= Decimal.zero) return AreaError.notPositive;
  if (area > PropertyLimits.maxArea) return AreaError.tooLarge;
  if (area.scale > PropertyLimits.maxAreaFractionDigits) {
    return AreaError.tooPrecise;
  }
  return null;
}
