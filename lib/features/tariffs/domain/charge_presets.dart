import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

/// Common Ukrainian bill items offered as one-tap starting points.
enum ChargePresetType {
  /// Per-unit charge of a meter; the title comes from the meter type.
  meter,
  rent,
  heating,
  maintenance,
  gasDistribution,
  garbage,
  internet,
}

/// A suggested charge: everything but the title (localized by the UI)
/// and the price (the user's own).
class ChargePreset {
  const new({
    required this.type,
    required this.kind,
    this.meter,
    this.zone = TariffZone.any,
    this.activeMonths = ActiveMonths.all,
  });

  final ChargePresetType type;
  final ChargeKind kind;
  final Meter? meter;
  final TariffZone zone;
  final ActiveMonths activeMonths;

  /// Stable id, used to pass a preset through a route.
  String get id => switch (meter) {
    final m? => '${type.name}:${m.id}:${zone.name}',
    null => type.name,
  };
}

/// Presets for [meters] in service and the usual fixed items, leaving out
/// what [existing] charges already cover.
List<ChargePreset> chargePresets({
  required List<Meter> meters,
  required List<Charge> existing,
  DateTime? today,
}) {
  final now = today ?? DateTime.now().toUtc();
  bool billed(String meterId, TariffZone zone) => existing.any(
    (c) =>
        c.kind == ChargeKind.perUnit &&
        c.meterId == meterId &&
        (c.zone == zone || c.zone == TariffZone.any || zone == TariffZone.any),
  );

  final meterPresets = [
    for (final meter in meters)
      if (!meter.isReplaced)
        for (final zone
            in meter.schemeAt(now) == MeterScheme.dayNight
                ? const [TariffZone.day, TariffZone.night]
                : const [TariffZone.any])
          if (!billed(meter.id, zone))
            ChargePreset(
              type: ChargePresetType.meter,
              kind: ChargeKind.perUnit,
              meter: meter,
              zone: zone,
            ),
  ];

  // Fixed items cannot be matched by title, so they are offered only while
  // no charge of that kind exists yet.
  bool hasKind(ChargeKind kind) => existing.any((c) => c.kind == kind);
  return [
    ...meterPresets,
    if (!hasKind(ChargeKind.fixed)) ...[
      const ChargePreset(type: ChargePresetType.rent, kind: ChargeKind.fixed),
      const ChargePreset(
        type: ChargePresetType.internet,
        kind: ChargeKind.fixed,
      ),
    ],
    if (!hasKind(ChargeKind.perCapacity) && !_hasGasDistribution(existing))
      const ChargePreset(
        type: ChargePresetType.gasDistribution,
        kind: ChargeKind.perCapacity,
      ),
    if (!hasKind(ChargeKind.perArea)) ...[
      ChargePreset(
        type: ChargePresetType.heating,
        kind: ChargeKind.perArea,
        activeMonths: ActiveMonths.heatingSeason,
      ),
      const ChargePreset(
        type: ChargePresetType.maintenance,
        kind: ChargeKind.perArea,
      ),
    ],
    if (!hasKind(ChargeKind.perPerson))
      const ChargePreset(
        type: ChargePresetType.garbage,
        kind: ChargeKind.perPerson,
      ),
  ];
}

/// Before per-capacity charges, gas distribution was added as a fixed
/// amount; such a charge still covers it.
bool _hasGasDistribution(List<Charge> existing) => existing.any(
  (c) =>
      c.kind == ChargeKind.fixed &&
      RegExp(
        'розподіл газу|распределение газа|gas distribution',
        caseSensitive: false,
      ).hasMatch(c.title),
);
