import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';

Decimal d(String v) => Decimal.parse(v);

final water = Meter(
  id: 'm1',
  propertyId: 'p1',
  type: MeterType.coldWater,
  unit: 'm3',
  digits: 5,
  fractionDigits: 3,
  installedAt: DateTime.utc(2026),
  initialValue: d('100'),
);

final power = Meter(
  id: 'm2',
  propertyId: 'p1',
  type: MeterType.electricity,
  unit: 'kWh',
  digits: 5,
  fractionDigits: 0,
  installedAt: DateTime.utc(2026),
  initialValue: d('1000'),
  initialValueNight: d('500'),
  schemes: [
    MeterSchemeChange(
      scheme: MeterScheme.dayNight,
      validFrom: DateTime.utc(2026),
    ),
  ],
);

Reading reading(
  String id,
  DateTime at,
  String value, {
  String meterId = 'm1',
  String? night,
}) => Reading(
  id: id,
  meterId: meterId,
  takenAt: at,
  value: d(value),
  valueNight: night == null ? null : d(night),
  source: ReadingSource.manual,
);

void main() {
  final today = DateTime.utc(2026, 6, 15);

  group('usageHistory', () {
    test('counts each reading from the previous point', () {
      final history = usageHistory(water, [
        reading('b', DateTime.utc(2026, 3), '112.5'),
        reading('a', DateTime.utc(2026, 2), '105'),
      ]);

      expect(history.map((h) => h.reading.id), ['a', 'b']);
      expect(history.map((h) => h.usage), [d('5'), d('7.5')]);
      expect(history.first.days, 31);
    });

    test('splits day and night', () {
      final history = usageHistory(power, [
        reading(
          'a',
          DateTime.utc(2026, 2),
          '1100',
          meterId: 'm2',
          night: '540',
        ),
      ]);

      expect(history.single.usage, d('100'));
      expect(history.single.usageNight, d('40'));
      expect(history.single.total, d('140'));
    });
  });

  group('checkReading', () {
    ReadingCheck check(
      String? value, {
      DateTime? at,
      List<Reading> others = const [],
      Meter? meter,
      String? night,
    }) => checkReading(
      meter: meter ?? water,
      others: others,
      takenAt: at ?? DateTime.utc(2026, 6),
      today: today,
      value: value == null ? null : d(value),
      valueNight: night == null ? null : d(night),
    );

    test('accepts a reading above the starting value', () {
      final result = check('104.25');

      expect(result.isValid, isTrue);
      expect(result.usage, d('4.25'));
      expect(result.previous.value, d('100'));
    });

    test('rejects a reading below the previous one', () {
      final result = check(
        '109',
        others: [reading('a', DateTime.utc(2026, 5), '110')],
      );

      expect(result.valueError, ReadingValueError.belowPrevious);
      expect(result.previous.value, d('110'));
    });

    test('rejects a past reading above the next one', () {
      final result = check(
        '120',
        at: DateTime.utc(2026, 4),
        others: [reading('a', DateTime.utc(2026, 5), '110')],
      );

      expect(result.valueError, ReadingValueError.aboveNext);
      expect(result.next?.value, d('110'));
    });

    test('rejects values that do not fit the drums', () {
      expect(
        check('1.2345').valueError,
        ReadingValueError.tooManyFractionDigits,
      );
      expect(check('123456').valueError, ReadingValueError.tooManyDigits);
      expect(check(null).valueError, ReadingValueError.missing);
    });

    test('rejects dates outside the meter life and duplicates', () {
      expect(
        check('101', at: DateTime.utc(2025, 12)).dateError,
        ReadingDateError.beforeStart,
      );
      expect(
        check('101', at: DateTime.utc(2026, 7)).dateError,
        ReadingDateError.inFuture,
      );
      expect(
        check(
          '120',
          others: [reading('a', DateTime.utc(2026, 6), '110')],
        ).dateError,
        ReadingDateError.duplicate,
      );
    });

    test('day/night meters need a valid night value', () {
      expect(check('1100', meter: power).nightError, ReadingValueError.missing);
      expect(
        check('1100', meter: power, night: '400').nightError,
        ReadingValueError.belowPrevious,
      );
      final ok = check('1100', meter: power, night: '550');
      expect(ok.isValid, isTrue);
      expect(ok.usage, d('150'));
    });

    test('warns when daily usage is over 3 times the average', () {
      final others = [
        reading('a', DateTime.utc(2026, 2), '103'),
        reading('b', DateTime.utc(2026, 3), '106'),
        reading('c', DateTime.utc(2026, 4), '109'),
      ];

      expect(
        check('112', at: DateTime.utc(2026, 5), others: others).anomaly,
        isNull,
      );
      expect(
        check('130', at: DateTime.utc(2026, 5), others: others).anomaly,
        UsageAnomaly.high,
      );
    });

    test('does not warn without enough history', () {
      final others = [reading('a', DateTime.utc(2026, 2), '101')];

      expect(check('190', others: others).anomaly, isNull);
    });

    test('warns when daily usage is under a third of the average', () {
      final others = [
        reading('a', DateTime.utc(2026, 2), '103'),
        reading('b', DateTime.utc(2026, 3), '106'),
        reading('c', DateTime.utc(2026, 4), '109'),
      ];

      expect(
        check('109.5', at: DateTime.utc(2026, 5), others: others).anomaly,
        UsageAnomaly.low,
      );
    });

    test('averages the last six intervals', () {
      // The first interval (+50) is older than the last six (+2 each).
      final first = DateTime.utc(2026, 1, 10);
      final others = [
        reading('a', first, '150'),
        for (var k = 1; k <= 6; k++)
          reading('k$k', first.add(Duration(days: 14 * k)), '${150 + k * 2}'),
      ];

      final result = check(
        '164',
        at: first.add(const Duration(days: 14 * 7)),
        others: others,
      );

      expect(result.averageUsage, d('2'));
      expect(result.anomaly, isNull);
    });

    test('lists the months between readings that have none', () {
      final others = [reading('a', DateTime.utc(2026, 3, 28), '103')];

      expect(
        check('110', at: DateTime.utc(2026, 6, 2), others: others).missedMonths,
        [DateTime.utc(2026, 4), DateTime.utc(2026, 5)],
      );
      expect(
        check('104', at: DateTime.utc(2026, 4), others: others).missedMonths,
        isEmpty,
      );
    });
  });

  group('monthsBetween', () {
    test('crosses the year', () {
      expect(monthsBetween(DateTime.utc(2025, 11, 30), DateTime.utc(2026, 2)), [
        DateTime.utc(2025, 12),
        DateTime.utc(2026),
      ]);
    });
  });
}
