import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Localized names of meter concepts.
extension MeterLabels on AppLocalizations {
  String meterTypeName(MeterType type) => switch (type) {
    MeterType.coldWater => meterTypeColdWater,
    MeterType.hotWater => meterTypeHotWater,
    MeterType.electricity => meterTypeElectricity,
    MeterType.gas => meterTypeGas,
    MeterType.heat => meterTypeHeat,
  };

  String meterSchemeName(MeterScheme scheme) => switch (scheme) {
    MeterScheme.single => meterSchemeSingle,
    MeterScheme.dayNight => meterSchemeDayNight,
  };

  /// Known unit codes are translated; anything else is shown as typed.
  String unitLabel(String unit) => switch (unit) {
    'm3' => unitCubicMeters,
    'm3_year' => unitCubicMetersPerYear,
    'm2' => unitSquareMeters,
    'month' => unitMonth,
    'person' => unitPerson,
    'kWh' => unitKilowattHours,
    'Gcal' => unitGigacalories,
    _ => unit,
  };

  String readingErrorMessage(
    ReadingError error, {
    required int digits,
    required int fractionDigits,
  }) => switch (error) {
    ReadingError.negative => readingErrorNegative,
    ReadingError.tooManyDigits => readingErrorTooManyDigits(digits),
    ReadingError.tooManyFractionDigits => readingErrorTooManyFractionDigits(
      fractionDigits,
    ),
  };
}
