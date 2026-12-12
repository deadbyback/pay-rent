import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';

/// Where one meter stands in a month: its reading, if taken, and how its
/// consumption changed.
class MeterMonth {
  const new({required this.meter, this.usage, this.change, this.anomaly});

  final Meter meter;

  /// The latest reading taken in the month with what was used since the
  /// one before; `null` while the month has no reading.
  final ReadingUsage? usage;

  /// Change of daily consumption against the interval before, as a
  /// fraction (0.12 is +12 %). `null` without an earlier interval or when
  /// nothing was used then.
  final double? change;

  /// The usage is far from the meter's usual; worth a second look.
  final UsageAnomaly? anomaly;

  Reading? get reading => usage?.reading;

  bool get isRead => usage != null;
}

/// A month's meter round: each meter in service with its reading.
class MeterRound {
  const new(this.meters);

  final List<MeterMonth> meters;

  int get done => meters.where((m) => m.isRead).length;

  int get total => meters.length;

  bool get isComplete => done == total;

  /// The first meter still to read, in the order shown.
  Meter? get next => meters.where((m) => !m.isRead).firstOrNull?.meter;
}

/// The round of [period] over [meters]; replaced meters are left out.
/// [readings] maps a meter id to its readings in any order.
MeterRound meterRound({
  required List<Meter> meters,
  required Map<String, List<Reading>> readings,
  required BillingPeriod period,
}) => MeterRound([
  for (final meter in meters)
    if (!meter.isReplaced)
      _month(meter, readings[meter.id] ?? const [], period),
]);

MeterMonth _month(Meter meter, List<Reading> readings, BillingPeriod period) {
  final history = usageHistory(meter, readings);
  final index = history.lastIndexWhere(
    (u) => period.includes(u.reading.takenAt),
  );
  if (index < 0) return MeterMonth(meter: meter);
  final current = history[index];
  double? change;
  if (index > 0) {
    final before = history[index - 1];
    final rateBefore = before.total.toDouble() / before.days;
    if (rateBefore > 0) {
      change = current.total.toDouble() / current.days / rateBefore - 1;
    }
  }
  final recent = history
      .sublist(0, index)
      .reversed
      .take(averageWindow)
      .toList();
  return MeterMonth(
    meter: meter,
    usage: current,
    change: change,
    anomaly: detectAnomaly(current.total, current.days, recent),
  );
}
