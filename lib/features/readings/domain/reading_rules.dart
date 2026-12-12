import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

/// A reading's consumption above the multiple of the average, or below
/// the average divided by it, that counts as unusual (FR-9).
const anomalyFactor = 3;

/// How many recent intervals make up the meter's usual consumption.
const averageWindow = 6;

/// Consumption far from the meter's usual, worth a second look: often a
/// misread digit, typed or recognized.
enum UsageAnomaly {
  /// Over [anomalyFactor] times the usual daily consumption.
  high,

  /// Under the usual daily consumption divided by [anomalyFactor].
  low,
}

/// The values a reading is compared with: the previous reading, or the
/// meter's starting values when there is none.
class ReadingPoint {
  const new({required this.takenAt, required this.value, this.valueNight});

  final DateTime takenAt;
  final Decimal value;
  final Decimal? valueNight;
}

/// A reading together with what was used since the previous point.
class ReadingUsage {
  const new({
    required this.reading,
    required this.usage,
    required this.days,
    this.usageNight,
  });

  final Reading reading;

  /// Consumption since the previous point; the day zone for day/night.
  final Decimal usage;

  /// Night consumption, when both points have a night value.
  final Decimal? usageNight;

  /// Days since the previous point, at least 1.
  final int days;

  Decimal get total => usage + (usageNight ?? Decimal.zero);
}

ReadingPoint _start(Meter meter) => ReadingPoint(
  takenAt: meter.installedAt,
  value: meter.initialValue,
  valueNight: meter.initialValueNight,
);

ReadingPoint _point(Reading r) =>
    ReadingPoint(takenAt: r.takenAt, value: r.value, valueNight: r.valueNight);

int _daysBetween(DateTime from, DateTime to) {
  final days = to.difference(from).inDays;
  return days < 1 ? 1 : days;
}

/// Consumption of each reading, oldest first. [readings] must belong to
/// [meter]; they are sorted here.
List<ReadingUsage> usageHistory(Meter meter, List<Reading> readings) {
  final sorted = [...readings]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
  var previous = _start(meter);
  return [
    for (final reading in sorted)
      () {
        final nightBefore = previous.valueNight;
        final nightNow = reading.valueNight;
        final usage = ReadingUsage(
          reading: reading,
          usage: reading.value - previous.value,
          usageNight: nightBefore != null && nightNow != null
              ? nightNow - nightBefore
              : null,
          days: _daysBetween(previous.takenAt, reading.takenAt),
        );
        previous = _point(reading);
        return usage;
      }(),
  ];
}

/// Problems with a reading's date.
enum ReadingDateError {
  /// Earlier than the meter's starting reading.
  beforeStart,

  /// Later than today.
  inFuture,

  /// The meter already has a reading on that day.
  duplicate,
}

/// Problems with a reading's value.
enum ReadingValueError {
  missing,
  negative,
  tooManyDigits,
  tooManyFractionDigits,

  /// Lower than the previous reading (FR-9). A replaced meter starts over
  /// as a new meter instead.
  belowPrevious,

  /// Higher than the next reading, when a past day is entered.
  aboveNext,
}

/// The outcome of checking a reading against the meter and its history.
class ReadingCheck {
  const new({
    required this.previous,
    required this.needsNight,
    this.next,
    this.dateError,
    this.valueError,
    this.nightError,
    this.usage,
    this.averageUsage,
    this.anomaly,
    this.missedMonths = const [],
  });

  final ReadingPoint previous;
  final ReadingPoint? next;

  /// The meter counts day and night separately on that day.
  final bool needsNight;

  final ReadingDateError? dateError;
  final ReadingValueError? valueError;
  final ReadingValueError? nightError;

  /// Total consumption since [previous], when the values are valid.
  final Decimal? usage;

  /// Average consumption per interval over the last [averageWindow]
  /// intervals before the reading; `null` without history.
  final Decimal? averageUsage;

  /// Daily consumption far from the recent average. A warning: the
  /// reading can still be saved. Needs two earlier intervals.
  final UsageAnomaly? anomaly;

  /// Calendar months between [previous] and the reading that have no
  /// reading, as the first day of each (UTC). Their bills lack a reading
  /// and this one's usage covers them too.
  final List<DateTime> missedMonths;

  bool get isValid =>
      dateError == null && valueError == null && nightError == null;
}

ReadingValueError? _fit(Meter meter, Decimal value) => switch (validateReading(
  value,
  digits: meter.digits,
  fractionDigits: meter.fractionDigits,
)) {
  null => null,
  ReadingError.negative => ReadingValueError.negative,
  ReadingError.tooManyDigits => ReadingValueError.tooManyDigits,
  ReadingError.tooManyFractionDigits => ReadingValueError.tooManyFractionDigits,
};

ReadingValueError? _order(Decimal value, Decimal? before, Decimal? after) {
  if (before != null && value < before) return ReadingValueError.belowPrevious;
  if (after != null && value > after) return ReadingValueError.aboveNext;
  return null;
}

/// Checks a reading of [meter] for [takenAt]. [others] are the meter's
/// other readings (when editing, without the one being edited); [today]
/// is the current calendar day. Missing values are reported as such.
ReadingCheck checkReading({
  required Meter meter,
  required List<Reading> others,
  required DateTime takenAt,
  required DateTime today,
  required Decimal? value,
  Decimal? valueNight,
}) {
  final sorted = [...others]..sort((a, b) => a.takenAt.compareTo(b.takenAt));
  final before = sorted.where((r) => r.takenAt.isBefore(takenAt)).toList();
  final after = sorted.where((r) => r.takenAt.isAfter(takenAt)).toList();
  final previous = before.isEmpty ? _start(meter) : _point(before.last);
  final next = after.isEmpty ? null : _point(after.first);
  final needsNight = meter.schemeAt(takenAt) == MeterScheme.dayNight;

  final dateError = takenAt.isBefore(meter.installedAt)
      ? ReadingDateError.beforeStart
      : takenAt.isAfter(today)
      ? ReadingDateError.inFuture
      : sorted.any((r) => r.takenAt == takenAt)
      ? ReadingDateError.duplicate
      : null;

  final valueError = value == null
      ? ReadingValueError.missing
      : _fit(meter, value) ?? _order(value, previous.value, next?.value);

  ReadingValueError? nightError;
  if (needsNight) {
    nightError = valueNight == null
        ? ReadingValueError.missing
        : _fit(meter, valueNight) ??
              _order(valueNight, previous.valueNight, next?.valueNight);
  }

  final recent = usageHistory(meter, before).reversed.take(averageWindow);
  final averageUsage = recent.isEmpty
      ? null
      : (recent.fold(Decimal.zero, (sum, h) => sum + h.total) /
                Decimal.fromInt(recent.length))
            .toDecimal(scaleOnInfinitePrecision: 3);

  Decimal? usage;
  UsageAnomaly? anomaly;
  if (value != null && valueError == null && nightError == null) {
    final nightBefore = previous.valueNight;
    usage =
        value -
        previous.value +
        (needsNight && valueNight != null && nightBefore != null
            ? valueNight - nightBefore
            : Decimal.zero);
    anomaly = detectAnomaly(
      usage,
      _daysBetween(previous.takenAt, takenAt),
      recent.toList(),
    );
  }

  return ReadingCheck(
    previous: previous,
    next: next,
    needsNight: needsNight,
    dateError: dateError,
    valueError: valueError,
    nightError: nightError,
    usage: usage,
    averageUsage: averageUsage,
    anomaly: anomaly,
    missedMonths: dateError == null
        ? monthsBetween(previous.takenAt, takenAt)
        : const [],
  );
}

/// Whether [usage] over [days] is far from the recent [history] (newest
/// first). Needs at least two earlier intervals, so a first month never
/// warns.
UsageAnomaly? detectAnomaly(
  Decimal usage,
  int days,
  List<ReadingUsage> history,
) {
  if (history.length < 2) return null;
  final rates = [for (final h in history) h.total.toDouble() / h.days];
  final average = rates.reduce((a, b) => a + b) / rates.length;
  if (average <= 0) return null;
  final rate = usage.toDouble() / days;
  if (rate > anomalyFactor * average) return UsageAnomaly.high;
  if (rate < average / anomalyFactor) return UsageAnomaly.low;
  return null;
}

/// The calendar months strictly between the months of [from] and [to],
/// as the first day of each (UTC).
List<DateTime> monthsBetween(DateTime from, DateTime to) => [
  for (
    var m = DateTime.utc(from.year, from.month + 1);
    m.isBefore(DateTime.utc(to.year, to.month));
    m = DateTime.utc(m.year, m.month + 1)
  )
    m,
];
