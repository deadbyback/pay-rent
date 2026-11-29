import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';

/// A meter photo attached to an exported bill as evidence (FR-22).
class EvidencePhoto {
  const new({
    required this.path,
    required this.takenAt,
    required this.readingId,
    this.sha256,
  });

  /// Absolute path of the stored file.
  final String path;

  /// When the photo was taken.
  final DateTime takenAt;
  final String readingId;
  final String? sha256;
}

/// One meter's readings in an exported bill: previous → current.
class MeterReadingRow {
  const new({
    required this.meter,
    required this.previousDate,
    required this.previous,
    required this.currentDate,
    required this.current,
    required this.usage,
    this.previousNight,
    this.currentNight,
    this.usageNight,
    this.photos = const [],
  });

  final Meter meter;

  /// The day of the previous reading, or the day the meter was installed.
  final DateTime previousDate;
  final Decimal previous;
  final Decimal? previousNight;
  final DateTime currentDate;
  final Decimal current;
  final Decimal? currentNight;

  /// Consumption over the month; the day zone for day/night meters.
  final Decimal usage;
  final Decimal? usageNight;
  final List<EvidencePhoto> photos;

  bool get hasNight => currentNight != null;
}

/// Everything an exported bill shows: property, charges, readings and
/// their photos.
class BillDocument {
  const new({
    required this.property,
    required this.statement,
    required this.readings,
  });

  final Property property;
  final Statement statement;
  final List<MeterReadingRow> readings;

  List<EvidencePhoto> get photos => [for (final row in readings) ...row.photos];
}

/// Collects the readings behind [statement]'s meter lines. [photos] maps
/// a reading id to its photo; readings without one are left out of it.
BillDocument buildBillDocument({
  required Property property,
  required Statement statement,
  required List<Meter> meters,
  required Map<String, List<Reading>> readings,
  Map<String, EvidencePhoto> photos = const {},
}) {
  final metersById = {for (final m in meters) m.id: m};
  final rows = <MeterReadingRow>[];
  final seen = <String>{};
  for (final line in statement.lines) {
    final meter = metersById[line.meterId];
    final currentId = line.currReadingId;
    if (meter == null || currentId == null || !seen.add(meter.id)) continue;
    final history = usageHistory(meter, readings[meter.id] ?? const []);
    final last = history.indexWhere((u) => u.reading.id == currentId);
    if (last < 0) continue;
    final previousId = line.prevReadingId;
    final first = previousId == null
        ? 0
        : history.indexWhere((u) => u.reading.id == previousId) + 1;
    if (first > last) continue;
    final span = history.sublist(first, last + 1);
    final before = first > 0 ? history[first - 1].reading : null;
    final current = span.last.reading;
    final nightUsages = [for (final u in span) ?u.usageNight];
    rows.add(
      MeterReadingRow(
        meter: meter,
        previousDate: before?.takenAt ?? meter.installedAt,
        previous: before?.value ?? meter.initialValue,
        previousNight: before == null
            ? meter.initialValueNight
            : before.valueNight,
        currentDate: current.takenAt,
        current: current.value,
        currentNight: current.valueNight,
        usage: span.fold(Decimal.zero, (sum, u) => sum + u.usage),
        usageNight: current.valueNight == null || nightUsages.isEmpty
            ? null
            : nightUsages.fold<Decimal>(Decimal.zero, (sum, n) => sum + n),
        photos: [for (final u in span) ?photos[u.reading.id]],
      ),
    );
  }
  return BillDocument(property: property, statement: statement, readings: rows);
}
