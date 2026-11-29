import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

void main() {
  const property = Property(id: 'p', name: 'Flat', role: PropertyRole.tenant);
  final november = BillingPeriod.of(2026, 11);
  final water = Meter(
    id: 'w',
    propertyId: 'p',
    type: MeterType.coldWater,
    unit: 'm3',
    digits: 5,
    fractionDigits: 3,
    installedAt: DateTime.utc(2026, 8),
    initialValue: Decimal.parse('100'),
  );
  final power = Meter(
    id: 'e',
    propertyId: 'p',
    type: MeterType.electricity,
    unit: 'kWh',
    digits: 6,
    fractionDigits: 0,
    installedAt: DateTime.utc(2026, 8),
    initialValue: Decimal.parse('1000'),
    initialValueNight: Decimal.parse('500'),
    schemes: [
      MeterSchemeChange(
        scheme: MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 8),
      ),
    ],
  );

  Reading reading(
    String id,
    String meterId,
    DateTime at,
    String value, {
    String? night,
    String? photoId,
  }) => Reading(
    id: id,
    meterId: meterId,
    takenAt: at,
    value: Decimal.parse(value),
    valueNight: night == null ? null : Decimal.parse(night),
    source: ReadingSource.manual,
    photoId: photoId,
  );

  StatementLine line(String meterId, String? prev, String curr) =>
      StatementLine(
        chargeId: 'c-$meterId',
        title: meterId,
        kind: ChargeKind.perUnit,
        unit: 'm3',
        meterId: meterId,
        amount: const Money.minor(100),
        prevReadingId: prev,
        currReadingId: curr,
      );

  test('shows previous and current readings with their photos', () {
    final photo = EvidencePhoto(
      path: '/photos/w2.jpg',
      takenAt: DateTime.utc(2026, 11, 28, 9),
      readingId: 'w2',
    );
    final doc = buildBillDocument(
      property: property,
      statement: Statement(
        propertyId: 'p',
        period: november,
        status: StatementStatus.closed,
        lines: [
          line('w', 'w1', 'w2'),
          // The night charge of the same meter adds no second row.
          line('e', null, 'e1'),
          line('e', null, 'e1').copyWith(chargeId: 'night'),
          const StatementLine(
            chargeId: 'rent',
            title: 'Rent',
            kind: ChargeKind.fixed,
            unit: QuantityUnits.month,
            amount: Money.minor(100),
          ),
        ],
      ),
      meters: [water, power],
      readings: {
        'w': [
          reading('w1', 'w', DateTime.utc(2026, 10, 30), '103.5'),
          reading('w2', 'w', DateTime.utc(2026, 11, 28), '107', photoId: 'x'),
        ],
        'e': [
          reading('e1', 'e', DateTime.utc(2026, 11, 28), '1120', night: '540'),
        ],
      },
      photos: {'w2': photo},
    );

    expect(doc.readings, hasLength(2));
    final w = doc.readings.first;
    expect(
      (w.previousDate, w.previous, w.current, w.usage, w.hasNight),
      (
        DateTime.utc(2026, 10, 30),
        Decimal.parse('103.5'),
        Decimal.parse('107'),
        Decimal.parse('3.5'),
        false,
      ),
    );
    expect(w.photos, [photo]);
    expect(doc.photos, [photo]);

    // Without an earlier reading, the meter's starting values count.
    final e = doc.readings.last;
    expect(
      (e.previousDate, e.previous, e.previousNight, e.usage, e.usageNight),
      (
        DateTime.utc(2026, 8),
        Decimal.parse('1000'),
        Decimal.parse('500'),
        Decimal.parse('120'),
        Decimal.parse('40'),
      ),
    );
    expect(e.photos, isEmpty);
  });

  test('sums several readings in a month', () {
    final doc = buildBillDocument(
      property: property,
      statement: Statement(
        propertyId: 'p',
        period: november,
        status: StatementStatus.draft,
        lines: [line('w', 'w1', 'w3')],
      ),
      meters: [water],
      readings: {
        'w': [
          reading('w1', 'w', DateTime.utc(2026, 10, 30), '103'),
          reading('w2', 'w', DateTime.utc(2026, 11, 10), '105'),
          reading('w3', 'w', DateTime.utc(2026, 11, 28), '108'),
        ],
      },
    );
    final w = doc.readings.single;
    expect(
      (w.previous, w.current, w.usage),
      (Decimal.parse('103'), Decimal.parse('108'), Decimal.parse('5')),
    );
  });

  test('a line without a reading adds no row', () {
    final doc = buildBillDocument(
      property: property,
      statement: Statement(
        propertyId: 'p',
        period: november,
        status: StatementStatus.draft,
        lines: [
          line('w', null, 'w1').copyWith(
            currReadingId: null,
            amount: null,
            issue: LineIssue.missingReading,
          ),
        ],
      ),
      meters: [water],
      readings: const {},
    );
    expect(doc.readings, isEmpty);
  });
}
