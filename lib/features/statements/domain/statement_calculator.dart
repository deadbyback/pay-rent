import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

/// A manual correction of a line (FR-21).
typedef LineAdjustment = ({Money amount, String? comment});

/// Order of lines in a statement, as on the Tariffs screen.
const List<ChargeKind> _kindOrder = [
  ChargeKind.perUnit,
  ChargeKind.perCapacity,
  ChargeKind.perArea,
  ChargeKind.fixed,
  ChargeKind.perPerson,
];

/// [quantity] × [price] in kopiykas, rounded half away from zero, once
/// per line (docs/ARCHITECTURE.md, section 5).
Money lineAmount(Decimal quantity, Decimal price) => Money.minor(
  (quantity * price * Decimal.fromInt(100)).round().toBigInt().toInt(),
);

/// A month's share of [annualCapacity] × [price] in kopiykas: the
/// capacity ÷ 12 × the tariff, rounded once like [lineAmount]. Kyivgaz's
/// own example: 150 m³ ÷ 12 × 0.384 = 4.80.
Money capacityAmount(Decimal annualCapacity, Decimal price) => Money.minor(
  (annualCapacity * price * Decimal.fromInt(100) / Decimal.fromInt(12))
      .round()
      .toInt(),
);

/// Computes a month's statement lines (FR-18).
///
/// * The price of each charge is the one in effect on the last day of
///   [period]; a charge whose first price starts later is left out.
/// * Seasonal charges are left out in their inactive months (FR-17).
/// * A per-unit charge bills the consumption of the readings taken in
///   [period], counted from the reading before them or the meter's start.
///   When the meter was replaced, the old meter's last consumption is
///   added, since its charges move to the new meter.
List<StatementLine> calculateStatement({
  required Property property,
  required BillingPeriod period,
  required List<Meter> meters,
  required Map<String, List<Reading>> readings,
  required List<Charge> charges,
  Map<String, LineAdjustment> adjustments = const {},
}) {
  final metersById = {for (final m in meters) m.id: m};
  final lines = <StatementLine>[];
  for (final kind in _kindOrder) {
    for (final charge in charges.where((c) => c.kind == kind)) {
      if (!charge.isActiveIn(period.month)) continue;
      final price = charge.priceAt(period.end);
      if (price == null) continue;
      final line = switch (kind) {
        ChargeKind.perUnit => _meterLine(
          charge,
          price,
          period,
          metersById,
          readings,
        ),
        ChargeKind.perArea => _quantityLine(
          charge,
          price,
          property.areaM2,
          QuantityUnits.squareMeters,
          missing: LineIssue.missingArea,
        ),
        ChargeKind.fixed => _quantityLine(
          charge,
          price,
          Decimal.one,
          QuantityUnits.month,
        ),
        ChargeKind.perPerson => _quantityLine(
          charge,
          price,
          Decimal.fromInt(property.residents),
          QuantityUnits.person,
        ),
        ChargeKind.perCapacity => _capacityLine(charge, price),
      };
      if (line == null) continue;
      final adjustment = adjustments[charge.id];
      lines.add(
        adjustment == null
            ? line
            : line.copyWith(
                adjustment: adjustment.amount,
                comment: adjustment.comment,
              ),
      );
    }
  }
  return lines;
}

StatementLine _quantityLine(
  Charge charge,
  Decimal price,
  Decimal? quantity,
  String unit, {
  LineIssue? missing,
}) => StatementLine(
  chargeId: charge.id,
  title: charge.title,
  kind: charge.kind,
  unit: unit,
  quantity: quantity,
  unitPrice: price,
  amount: quantity == null ? null : lineAmount(quantity, price),
  issue: quantity == null ? missing : null,
);

/// The quantity is the annual capacity; the amount is a twelfth of it
/// times the price.
StatementLine _capacityLine(Charge charge, Decimal price) {
  final capacity = charge.annualCapacity;
  return StatementLine(
    chargeId: charge.id,
    title: charge.title,
    kind: charge.kind,
    unit: QuantityUnits.cubicMetersPerYear,
    quantity: capacity,
    unitPrice: price,
    amount: capacity == null ? null : capacityAmount(capacity, price),
    issue: capacity == null ? LineIssue.missingCapacity : null,
  );
}

/// The meter of the charge and the meters it replaced, newest first.
List<Meter> _chain(String meterId, Map<String, Meter> meters) {
  final chain = <Meter>[];
  String? id = meterId;
  while (id != null) {
    final meter = meters[id];
    if (meter == null || chain.contains(meter)) break;
    chain.add(meter);
    id = meters.values.where((m) => m.replacedById == meter.id).firstOrNull?.id;
  }
  return chain;
}

/// Consumption of one reading in the zone a charge bills. A night value
/// that cannot be compared yet (the meter just switched to day/night)
/// counts as zero.
Decimal _zoneUsage(ReadingUsage usage, TariffZone zone) => switch (zone) {
  TariffZone.day => usage.usage,
  TariffZone.night => usage.usageNight ?? Decimal.zero,
  TariffZone.any => usage.total,
};

StatementLine? _meterLine(
  Charge charge,
  Decimal price,
  BillingPeriod period,
  Map<String, Meter> meters,
  Map<String, List<Reading>> readings,
) {
  final chain = _chain(charge.meterId ?? '', meters);
  // Meters that existed in the month and were not replaced before it.
  final active = [
    for (final (i, meter) in chain.indexed)
      if (!meter.installedAt.isAfter(period.end) &&
          (i == 0 || !chain[i - 1].installedAt.isBefore(period.start)))
        meter,
  ];
  if (active.isEmpty) return null;
  final main = active.first;

  var quantity = Decimal.zero;
  var meterCount = 0;
  ReadingUsage? first;
  ReadingUsage? last;
  for (final meter in active) {
    final inPeriod = [
      for (final usage in usageHistory(meter, readings[meter.id] ?? const []))
        if (period.includes(usage.reading.takenAt)) usage,
    ];
    if (inPeriod.isEmpty) continue;
    meterCount++;
    for (final usage in inPeriod) {
      quantity += _zoneUsage(usage, charge.zone);
    }
    if (meter == main) (first, last) = (inPeriod.first, inPeriod.last);
  }

  final base = StatementLine(
    chargeId: charge.id,
    title: charge.title,
    kind: charge.kind,
    unit: main.unit,
    meterId: main.id,
    unitPrice: price,
  );
  if (last == null || first == null) {
    return base.copyWith(issue: LineIssue.missingReading);
  }

  // Shown as "previous → current" only when one meter and one zone made
  // up the consumption.
  final night = charge.zone == TariffZone.night;
  final oneZone =
      charge.zone != TariffZone.any ||
      main.schemeAt(period.end) == MeterScheme.single;
  final current = night ? last.reading.valueNight : last.reading.value;
  final currentFirst = night ? first.reading.valueNight : first.reading.value;
  final firstUsage = night ? first.usageNight : first.usage;
  final showValues =
      meterCount == 1 &&
      oneZone &&
      current != null &&
      currentFirst != null &&
      firstUsage != null;
  final readingsOfMain = usageHistory(main, readings[main.id] ?? const []);
  final firstIndex = readingsOfMain.indexWhere(
    (u) => u.reading.id == first!.reading.id,
  );
  return base.copyWith(
    quantity: quantity,
    amount: lineAmount(quantity, price),
    prevValue: showValues ? currentFirst - firstUsage : null,
    currValue: showValues ? current : null,
    prevReadingId: firstIndex > 0
        ? readingsOfMain[firstIndex - 1].reading.id
        : null,
    currReadingId: last.reading.id,
  );
}
