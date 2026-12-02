import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';

Meter meter(String id, {String? replacedBy}) => Meter(
  id: id,
  propertyId: 'p1',
  type: MeterType.coldWater,
  unit: 'm3',
  digits: 5,
  fractionDigits: 3,
  installedAt: DateTime.utc(2026, 8),
  initialValue: Decimal.fromInt(100),
  replacedById: replacedBy,
);

Reading reading(String meterId, DateTime at, int value) => Reading(
  id: '$meterId-${at.month}',
  meterId: meterId,
  takenAt: at,
  value: Decimal.fromInt(value),
  source: ReadingSource.manual,
);

void main() {
  final november = BillingPeriod.of(2026, 11);

  test('counts the meters read in the month and finds the next one', () {
    final round = meterRound(
      meters: [
        meter('a'),
        meter('b'),
        meter('old', replacedBy: 'a'),
      ],
      readings: {
        'a': [reading('a', DateTime.utc(2026, 11, 20), 110)],
      },
      period: november,
    );

    expect(round.total, 2);
    expect(round.done, 1);
    expect(round.isComplete, isFalse);
    expect(round.next?.id, 'b');
  });

  test('compares daily usage with the interval before', () {
    final round = meterRound(
      meters: [meter('a')],
      readings: {
        'a': [
          // Sep 1 → Oct 1: 30 m³ over 30 days; Oct 1 → Nov 1: 31 days.
          reading('a', DateTime.utc(2026, 10), 130),
          reading('a', DateTime.utc(2026, 11), 161),
          reading('a', DateTime.utc(2026, 9), 100),
        ],
      },
      period: november,
    );

    final a = round.meters.single;
    expect(a.reading?.value, Decimal.fromInt(161));
    expect(a.change, closeTo(0, 0.0001));
  });

  test('has no change for the first reading', () {
    final round = meterRound(
      meters: [meter('a')],
      readings: {
        'a': [reading('a', DateTime.utc(2026, 11, 5), 120)],
      },
      period: november,
    );

    expect(round.meters.single.change, isNull);
    expect(round.isComplete, isTrue);
  });
}
