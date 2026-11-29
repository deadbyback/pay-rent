import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/reminders/domain/reminder_planner.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';

void main() {
  // Local time: November 20, 2026, noon.
  final now = DateTime(2026, 11, 20, 12);
  final november = BillingPeriod.of(2026, 11);
  final october = BillingPeriod.of(2026, 10);

  Meter meter(String id, {DateTime? installedAt, String? replacedBy}) => Meter(
    id: id,
    propertyId: 'p',
    type: MeterType.coldWater,
    unit: 'm3',
    digits: 5,
    fractionDigits: 3,
    installedAt: installedAt ?? DateTime.utc(2026, 8),
    initialValue: Decimal.zero,
    replacedById: replacedBy,
  );

  Reading reading(String meterId, DateTime at) => Reading(
    id: '$meterId-$at',
    meterId: meterId,
    takenAt: at,
    value: Decimal.one,
    source: ReadingSource.manual,
  );

  Reminder readingsOn(int day, {int minutes = 9 * 60, bool enabled = true}) =>
      Reminder(
        propertyId: 'p',
        type: ReminderType.readings,
        dayOfMonth: day,
        timeMinutes: minutes,
        enabled: enabled,
      );

  Reminder paymentOn(int day, {int minutes = 9 * 60}) => Reminder(
    propertyId: 'p',
    type: ReminderType.payment,
    dayOfMonth: day,
    timeMinutes: minutes,
    enabled: true,
  );

  List<PlannedNotification> plan({
    List<Reminder> reminders = const [],
    List<Meter>? meters,
    List<Reading> readings = const [],
    Map<BillingPeriod, BillInfo> bills = const {},
    DateTime? at,
  }) {
    final byMeter = <String, List<Reading>>{};
    for (final r in readings) {
      byMeter.putIfAbsent(r.meterId, () => []).add(r);
    }
    return planReminders(
      now: at ?? now,
      reminders: reminders,
      meters: meters ?? [meter('w'), meter('e')],
      readings: byMeter,
      bills: bills,
    );
  }

  String describe(PlannedNotification n) =>
      '${n.at.month}-${n.at.day} ${n.at.hour}:${n.at.minute} '
      '${n.main.kind.name} ${n.main.period.key}'
      '${n.also.map((a) => ' +${a.kind.name}').join()}';

  test('readings: the chosen day and the last day of each month', () {
    final result = plan(reminders: [readingsOn(25)]);
    expect(result.map(describe), [
      '11-25 9:0 readingsDue 2026-11',
      '11-30 9:0 readingsMissing 2026-11',
      '12-25 9:0 readingsDue 2026-12',
      '12-31 9:0 readingsMissing 2026-12',
    ]);
    expect(result.first.main.meterIds, ['w', 'e']);
  });

  test('a reminder day already passed this month starts next month', () {
    final result = plan(reminders: [readingsOn(5)]);
    expect(result.first.main.period, november);
    expect(result.first.main.kind, ReminderKind.readingsMissing);
    expect(result[1].at, DateTime(2026, 12, 5, 9));
  });

  test('meters already read this month are left out', () {
    final result = plan(
      reminders: [readingsOn(25)],
      readings: [reading('w', DateTime.utc(2026, 11, 18))],
    );
    expect(result.first.main.meterIds, ['e']);

    final allRead = plan(
      reminders: [readingsOn(25)],
      readings: [
        reading('w', DateTime.utc(2026, 11, 18)),
        reading('e', DateTime.utc(2026, 11, 19)),
      ],
    );
    expect(allRead.first.main.period, BillingPeriod.of(2026, 12));
  });

  test('replaced and not yet installed meters are not asked for', () {
    expect(
      metersToRead(november, [
        meter('old', replacedBy: 'new'),
        meter('later', installedAt: DateTime.utc(2026, 12, 2)),
        meter('w'),
      ], const {}),
      ['w'],
    );
  });

  test('disabled reminders and no meters plan nothing', () {
    expect(plan(reminders: [readingsOn(25, enabled: false)]), isEmpty);
    expect(plan(reminders: [readingsOn(25)], meters: const []), isEmpty);
  });

  test('quiet hours move a reminder into the day', () {
    expect(
      plan(reminders: [readingsOn(25, minutes: 6 * 60)]).first.at,
      DateTime(2026, 11, 25, 8),
    );
    expect(
      plan(reminders: [readingsOn(25, minutes: 23 * 60 + 30)]).first.at,
      DateTime(2026, 11, 25, 21, 59),
    );
  });

  test('payment: two days before, on the due day and the day after', () {
    final result = plan(
      reminders: [paymentOn(10)],
      bills: {
        november: (total: const Money.minor(1500000), paid: false),
        october: (total: const Money.minor(1400000), paid: true),
      },
    );
    expect(result.map(describe), [
      '12-8 9:0 paymentDue 2026-11',
      '12-10 9:0 paymentDue 2026-11',
      '12-11 9:0 paymentOverdue 2026-11',
    ]);
    expect(result.first.main.amount, const Money.minor(1500000));
    expect(result.first.main.dueDate, DateTime(2026, 12, 10));
  });

  test('last month’s unpaid bill is still reminded this month', () {
    final result = plan(
      reminders: [paymentOn(25)],
      bills: {october: (total: const Money.minor(100), paid: false)},
    );
    expect(result.map(describe), [
      '11-23 9:0 paymentDue 2026-10',
      '11-25 9:0 paymentDue 2026-10',
      '11-26 9:0 paymentOverdue 2026-10',
    ]);
  });

  test('a due day early in the month reminds at the end of the last one', () {
    final result = plan(
      reminders: [paymentOn(1)],
      bills: {november: (total: const Money.minor(100), paid: false)},
    );
    expect(result.first.at, DateTime(2026, 11, 29, 9));
  });

  test('one notification a day: the payment leads, readings join it', () {
    final result = plan(
      reminders: [
        readingsOn(10, minutes: 18 * 60),
        paymentOn(10),
      ],
      bills: {november: (total: const Money.minor(100), paid: false)},
    );
    final december10 = result.firstWhere(
      (n) => n.at.month == 12 && n.at.day == 10,
    );
    expect(describe(december10), '12-10 9:0 paymentDue 2026-11 +readingsDue');
    expect(
      result.where((n) => n.at.month == 12 && n.at.day == 10),
      hasLength(1),
    );
  });

  test('nothing is planned beyond the horizon', () {
    final result = plan(reminders: [readingsOn(25)]);
    final limit = now.add(const Duration(days: planHorizonDays));
    expect(result.every((n) => !n.at.isAfter(limit)), isTrue);
  });
}
