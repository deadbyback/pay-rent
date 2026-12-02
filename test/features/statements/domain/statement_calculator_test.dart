import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/domain/statement_calculator.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

Decimal d(String value) => Decimal.parse(value);

void main() {
  final november = BillingPeriod.of(2026, 11);
  final property = Property(
    id: 'p',
    name: 'Flat',
    role: PropertyRole.tenant,
    areaM2: d('54.3'),
    residents: 2,
  );

  Meter meter(
    String id, {
    MeterType type = MeterType.coldWater,
    DateTime? installedAt,
    String initial = '100',
    String? initialNight,
    MeterScheme scheme = MeterScheme.single,
    String? replacedBy,
  }) => Meter(
    id: id,
    propertyId: 'p',
    type: type,
    unit: type.unit,
    digits: type.digits,
    fractionDigits: type.fractionDigits,
    installedAt: installedAt ?? DateTime.utc(2026, 8),
    initialValue: d(initial),
    initialValueNight: initialNight == null ? null : d(initialNight),
    replacedById: replacedBy,
    schemes: [
      MeterSchemeChange(
        scheme: scheme,
        validFrom: installedAt ?? DateTime.utc(2026, 8),
      ),
    ],
  );

  var nextReading = 0;
  Reading reading(String meterId, DateTime at, String value, [String? night]) =>
      Reading(
        id: 'r${nextReading++}',
        meterId: meterId,
        takenAt: at,
        value: d(value),
        valueNight: night == null ? null : d(night),
        source: ReadingSource.manual,
      );

  Charge charge(
    String id,
    ChargeKind kind,
    String price, {
    String? meterId,
    TariffZone zone = TariffZone.any,
    ActiveMonths? months,
    DateTime? from,
    List<TariffRate>? rates,
  }) => Charge(
    id: id,
    propertyId: 'p',
    kind: kind,
    title: id,
    meterId: meterId,
    zone: zone,
    activeMonths: months ?? ActiveMonths.all,
    rates:
        rates ??
        [TariffRate(price: d(price), validFrom: from ?? DateTime.utc(2026))],
  );

  List<StatementLine> calculate({
    required List<Charge> charges,
    Property? place,
    BillingPeriod? period,
    List<Meter> meters = const [],
    List<Reading> readings = const [],
    Map<String, LineAdjustment> adjustments = const {},
  }) {
    final byMeter = <String, List<Reading>>{};
    for (final r in readings) {
      byMeter.putIfAbsent(r.meterId, () => []).add(r);
    }
    return calculateStatement(
      property: place ?? property,
      period: period ?? november,
      meters: meters,
      readings: byMeter,
      charges: charges,
      adjustments: adjustments,
    );
  }

  group('lineAmount', () {
    test('rounds half away from zero to kopiykas', () {
      expect(lineAmount(d('3.5'), d('30.384')), const Money.minor(10634));
      expect(lineAmount(d('0.125'), d('1')), const Money.minor(13));
      expect(lineAmount(d('0.124'), d('1')), const Money.minor(12));
      expect(lineAmount(d('182'), d('4.32')), const Money.minor(78624));
    });
  });

  group('capacityAmount', () {
    test('is a twelfth of capacity × price, rounded once', () {
      // Kyivgaz's own example.
      expect(capacityAmount(d('150'), d('0.384')), const Money.minor(480));
      // 1000 / 12 × 1.788 = 149.0 exactly.
      expect(capacityAmount(d('1000'), d('1.788')), const Money.minor(14900));
      // 700 / 12 × 0.516 = 30.1 exactly; 701 → 30.143 → 30.14.
      expect(capacityAmount(d('701'), d('0.516')), const Money.minor(3014));
    });
  });

  group('calculateStatement', () {
    test('bills the readings of the month from the previous one', () {
      final water = meter('w');
      final lines = calculate(
        meters: [water],
        readings: [
          reading('w', DateTime.utc(2026, 9, 30), '104'),
          reading('w', DateTime.utc(2026, 10, 31), '107.5'),
          reading('w', DateTime.utc(2026, 11, 15), '109'),
          reading('w', DateTime.utc(2026, 11, 30), '111'),
          reading('w', DateTime.utc(2026, 12, 2), '200'),
        ],
        charges: [charge('Water', ChargeKind.perUnit, '30.384', meterId: 'w')],
      );
      final line = lines.single;
      expect(line.quantity, d('3.5'));
      expect((line.prevValue, line.currValue), (d('107.5'), d('111')));
      expect(line.amount, const Money.minor(10634));
      expect(line.unit, 'm3');
      expect(line.issue, isNull);
    });

    test('the first month counts from the starting value', () {
      final lines = calculate(
        meters: [meter('w')],
        readings: [reading('w', DateTime.utc(2026, 11, 30), '104')],
        charges: [charge('Water', ChargeKind.perUnit, '10', meterId: 'w')],
      );
      expect(lines.single.quantity, d('4'));
      expect(lines.single.prevValue, d('100'));
      expect(lines.single.prevReadingId, isNull);
    });

    test('a meter without a reading in the month is missing', () {
      final lines = calculate(
        meters: [meter('w')],
        readings: [reading('w', DateTime.utc(2026, 10, 30), '104')],
        charges: [charge('Water', ChargeKind.perUnit, '10', meterId: 'w')],
      );
      expect(lines.single.issue, LineIssue.missingReading);
      expect(lines.single.amount, isNull);
      expect(lines.single.total, isNull);
    });

    test('day/night meters bill each zone', () {
      final power = meter(
        'e',
        type: MeterType.electricity,
        initial: '1000',
        initialNight: '500',
        scheme: MeterScheme.dayNight,
      );
      final lines = calculate(
        meters: [power],
        readings: [reading('e', DateTime.utc(2026, 11, 30), '1120', '560')],
        charges: [
          charge(
            'Day',
            ChargeKind.perUnit,
            '4.32',
            meterId: 'e',
            zone: TariffZone.day,
          ),
          charge(
            'Night',
            ChargeKind.perUnit,
            '2.16',
            meterId: 'e',
            zone: TariffZone.night,
          ),
          charge('Both', ChargeKind.perUnit, '1', meterId: 'e'),
        ],
      );
      expect(lines.map((l) => l.quantity), [d('120'), d('60'), d('180')]);
      expect((lines[1].prevValue, lines[1].currValue), (d('500'), d('560')));
      expect(lines[2].prevValue, isNull);
      expect(lines.map((l) => l.amount?.minor), [51840, 12960, 18000]);
    });

    test('a replaced meter adds its last consumption', () {
      final old = meter('old', replacedBy: 'new');
      final replacement = meter(
        'new',
        installedAt: DateTime.utc(2026, 11, 10),
        initial: '0',
      );
      final lines = calculate(
        meters: [old, replacement],
        readings: [
          reading('old', DateTime.utc(2026, 10, 31), '110'),
          reading('old', DateTime.utc(2026, 11, 10), '113'),
          reading('new', DateTime.utc(2026, 11, 30), '2'),
        ],
        charges: [charge('Water', ChargeKind.perUnit, '10', meterId: 'new')],
      );
      final line = lines.single;
      expect(line.quantity, d('5'));
      expect(line.meterId, 'new');
      expect(line.prevValue, isNull);
    });

    test('a past month bills the meter that was in service then', () {
      final old = meter('old', replacedBy: 'new');
      final replacement = meter(
        'new',
        installedAt: DateTime.utc(2026, 11, 10),
        initial: '0',
      );
      final lines = calculate(
        period: BillingPeriod.of(2026, 9),
        meters: [old, replacement],
        readings: [reading('old', DateTime.utc(2026, 9, 30), '104')],
        charges: [charge('Water', ChargeKind.perUnit, '10', meterId: 'new')],
      );
      expect(lines.single.meterId, 'old');
      expect(lines.single.quantity, d('4'));
    });

    test('a meter installed after the month leaves the charge out', () {
      final lines = calculate(
        period: BillingPeriod.of(2026, 7),
        meters: [meter('w')],
        charges: [charge('Water', ChargeKind.perUnit, '10', meterId: 'w')],
      );
      expect(lines, isEmpty);
    });

    test('area, residents and fixed amounts', () {
      final lines = calculate(
        charges: [
          charge('Rent', ChargeKind.fixed, '12000'),
          charge('Garbage', ChargeKind.perPerson, '45.5'),
          charge('Heating', ChargeKind.perArea, '47.58'),
        ],
      );
      expect(lines.map((l) => l.title), ['Heating', 'Rent', 'Garbage']);
      expect(lines.map((l) => l.quantity), [d('54.3'), d('1'), d('2')]);
      expect(lines.map((l) => l.unit), ['m2', 'month', 'person']);
      expect(lines.map((l) => l.amount?.minor), [258359, 1200000, 9100]);
    });

    test('gas distribution bills a twelfth of the annual capacity', () {
      final lines = calculate(
        meters: [meter('g', type: MeterType.gas)],
        charges: [
          charge('Gas', ChargeKind.perUnit, '7.96', meterId: 'g'),
          charge(
            'Distribution',
            ChargeKind.perCapacity,
            '1.788',
          ).copyWith(annualCapacity: d('1200')),
          charge('Rent', ChargeKind.fixed, '12000'),
        ],
        readings: [reading('g', DateTime.utc(2026, 11, 3), '150')],
      );
      expect(lines.map((l) => l.title), ['Gas', 'Distribution', 'Rent']);
      final distribution = lines[1];
      expect(distribution.quantity, d('1200'));
      expect(distribution.unit, QuantityUnits.cubicMetersPerYear);
      expect(distribution.amount, const Money.minor(17880));
      expect(distribution.issue, isNull);
    });

    test('gas distribution needs the annual capacity', () {
      final lines = calculate(
        charges: [charge('Distribution', ChargeKind.perCapacity, '1.788')],
      );
      expect(lines.single.issue, LineIssue.missingCapacity);
      expect(lines.single.amount, isNull);
    });

    test('per-m² charges need the area', () {
      final lines = calculate(
        place: property.copyWith(areaM2: null),
        charges: [charge('Heating', ChargeKind.perArea, '47.58')],
      );
      expect(lines.single.issue, LineIssue.missingArea);
    });

    test('seasonal charges skip their inactive months', () {
      final heating = charge(
        'Heating',
        ChargeKind.perArea,
        '47.58',
        months: ActiveMonths.heatingSeason,
      );
      expect(calculate(charges: [heating]), hasLength(1));
      expect(
        calculate(period: BillingPeriod.of(2026, 6), charges: [heating]),
        isEmpty,
      );
    });

    test('uses the price in effect at the end of the month', () {
      final internet = charge(
        'Internet',
        ChargeKind.fixed,
        '',
        rates: [
          TariffRate(price: d('250'), validFrom: DateTime.utc(2026)),
          TariffRate(price: d('300'), validFrom: DateTime.utc(2026, 11, 30)),
          TariffRate(price: d('350'), validFrom: DateTime.utc(2026, 12)),
        ],
      );
      expect(calculate(charges: [internet]).single.unitPrice, d('300'));
      expect(
        calculate(
          period: BillingPeriod.of(2026, 10),
          charges: [internet],
        ).single.unitPrice,
        d('250'),
      );
      expect(
        calculate(
          charges: [
            internet.copyWith(rates: [internet.rates.last]),
          ],
        ),
        isEmpty,
      );
    });

    test('adjustments add to the line total', () {
      final lines = calculate(
        charges: [charge('Rent', ChargeKind.fixed, '12000')],
        adjustments: {
          'Rent': (amount: const Money.minor(-50000), comment: 'Discount'),
        },
      );
      expect(lines.single.total, const Money.minor(1150000));
      expect(lines.single.comment, 'Discount');
      expect(lines.single.isAdjusted, isTrue);
    });
  });

  group('BillingPeriod', () {
    test('knows its days and neighbours', () {
      expect(november.start, DateTime.utc(2026, 11));
      expect(november.end, DateTime.utc(2026, 11, 30));
      expect(BillingPeriod.of(2026, 12).next, BillingPeriod.of(2027, 1));
      expect(BillingPeriod.of(2027, 1).previous.key, '2026-12');
      expect(BillingPeriod.of(2028, 2).end, DateTime.utc(2028, 2, 29));
      expect(november.includes(DateTime.utc(2026, 11, 30)), isTrue);
      expect(november.includes(DateTime.utc(2026, 12)), isFalse);
    });

    test('parses its key', () {
      expect(BillingPeriod.tryParse('2026-11'), november);
      expect(BillingPeriod.tryParse('2026-13'), isNull);
      expect(BillingPeriod.tryParse('26-11'), isNull);
    });
  });

  group('Statement', () {
    test('totals known lines and is complete without issues', () {
      final statement = Statement(
        propertyId: 'p',
        period: november,
        status: StatementStatus.draft,
        lines: [
          const StatementLine(
            chargeId: 'a',
            title: 'a',
            kind: ChargeKind.fixed,
            unit: 'month',
            amount: Money.minor(100),
            adjustment: Money.minor(-10),
          ),
          const StatementLine(
            chargeId: 'b',
            title: 'b',
            kind: ChargeKind.perUnit,
            unit: 'm3',
            issue: LineIssue.missingReading,
          ),
        ],
      );
      expect(statement.total, const Money.minor(90));
      expect(statement.isComplete, isFalse);
    });
  });
}
