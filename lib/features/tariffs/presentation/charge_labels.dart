import 'package:intl/intl.dart' show DateFormat;
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Localized names of tariff concepts.
extension ChargeLabels on AppLocalizations {
  String chargeKindName(ChargeKind kind) => switch (kind) {
    ChargeKind.perUnit => chargeKindPerUnit,
    ChargeKind.perArea => chargeKindPerArea,
    ChargeKind.fixed => chargeKindFixed,
    ChargeKind.perPerson => chargeKindPerPerson,
    ChargeKind.perCapacity => chargeKindPerCapacity,
  };

  String tariffZoneName(TariffZone zone) => switch (zone) {
    TariffZone.any => chargeZoneAny,
    TariffZone.day => chargeZoneDay,
    TariffZone.night => chargeZoneNight,
  };

  /// Default title of a charge billed by a meter of [type].
  String meterChargeTitle(MeterType type, TariffZone zone) {
    final name = meterTypeName(type);
    return switch (zone) {
      TariffZone.any => name,
      TariffZone.day => chargeTitleDay(name),
      TariffZone.night => chargeTitleNight(name),
    };
  }

  String presetTitle(ChargePreset preset) => switch (preset.type) {
    ChargePresetType.meter => meterChargeTitle(preset.meter!.type, preset.zone),
    ChargePresetType.rent => chargePresetRent,
    ChargePresetType.heating => chargePresetHeating,
    ChargePresetType.maintenance => chargePresetMaintenance,
    ChargePresetType.gasDistribution => chargePresetGasDistribution,
    ChargePresetType.garbage => chargePresetGarbage,
    ChargePresetType.internet => chargePresetInternet,
  };

  /// What a price is per: `kWh`, `m²`, `month` or `person`.
  String priceUnit(ChargeKind kind, {Meter? meter}) => switch (kind) {
    ChargeKind.perUnit => meter == null ? '' : unitLabel(meter.unit),
    ChargeKind.perArea => unitSquareMeters,
    ChargeKind.fixed => unitMonth,
    ChargeKind.perPerson => unitPerson,
    ChargeKind.perCapacity => unitCubicMeters,
  };

  /// [price] with its unit, for example `4,32 ₴/kWh`.
  String priceWithUnit(String price, ChargeKind kind, {Meter? meter}) {
    final unit = priceUnit(kind, meter: meter);
    return unit.isEmpty ? price : '$price/$unit';
  }

  /// The months a charge applies in, for example `Oct – Apr`, or `null`
  /// all year.
  String? seasonText(ActiveMonths months) {
    if (months.isAllYear) return null;
    final format = DateFormat.MMM(localeName);
    String name(int month) => format.format(DateTime(2026, month));
    return [
      for (final (first, last) in months.ranges)
        if (first == last) name(first) else '${name(first)} – ${name(last)}',
    ].join(', ');
  }
}
