import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/reminders/domain/reminder_planner.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';

void main() {
  const gasWindow = SubmissionWindow(fromDay: 1, toDay: 5);
  const powerWindow = SubmissionWindow(fromDay: -2, toDay: 3);

  Meter meter(
    String id,
    MeterType type, {
    SubmissionWindow? window,
    String? replacedBy,
  }) => Meter(
    id: id,
    propertyId: 'p',
    type: type,
    unit: type.unit,
    digits: 5,
    fractionDigits: type.fractionDigits,
    installedAt: DateTime.utc(2026, 8),
    initialValue: Decimal.zero,
    replacedById: replacedBy,
    supplier: window == null ? null : MeterSupplier(window: window),
  );

  const submissionReminder = Reminder(
    propertyId: 'p',
    type: ReminderType.submission,
    dayOfMonth: 1,
    timeMinutes: 10 * 60,
    enabled: true,
  );

  String describe(PlannedNotification n) =>
      '${n.at.month}-${n.at.day} ${n.at.hour}:00 ${n.main.kind.name} '
      '${n.main.meterIds.join(',')}'
      '${n.also.map((a) => ' +${a.kind.name}').join()}';

  List<PlannedNotification> plan({
    required List<Meter> meters,
    DateTime? now,
    Map<String, DateTime> lastSubmitted = const {},
  }) => planReminders(
    now: now ?? DateTime(2026, 11, 20, 12),
    reminders: [submissionReminder],
    meters: meters,
    readings: const {},
    bills: const {},
    lastSubmitted: lastSubmitted,
  );

  group('submission reminders', () {
    test('when each window opens and on its last day', () {
      final result = plan(
        meters: [
          meter('g', MeterType.gas, window: gasWindow),
          meter('e', MeterType.electricity, window: powerWindow),
          meter('w', MeterType.coldWater),
        ],
      );
      expect(result.take(5).map(describe), [
        '11-29 10:00 submissionOpen e',
        '12-1 10:00 submissionOpen g',
        '12-3 10:00 submissionClosing e',
        '12-5 10:00 submissionClosing g',
        '12-30 10:00 submissionOpen e',
      ]);
      expect(result.first.main.dueDate, DateTime(2026, 12, 3));
    });

    test('meters of the same window share one notification', () {
      final result = plan(
        meters: [
          meter('g1', MeterType.gas, window: gasWindow),
          meter('g2', MeterType.gas, window: gasWindow),
        ],
      );
      expect(describe(result.first), '12-1 10:00 submissionOpen g1,g2');
    });

    test('a reading sent inside the window stops its reminders', () {
      final result = plan(
        now: DateTime(2026, 12, 2, 8),
        meters: [meter('g', MeterType.gas, window: gasWindow)],
        lastSubmitted: {'g': DateTime(2026, 12, 1, 15)},
      );
      expect(result.first.at, DateTime(2027, 1, 1, 10));
    });

    test('replaced meters and meters without a supplier get none', () {
      final result = plan(
        meters: [
          meter('old', MeterType.gas, window: gasWindow, replacedBy: 'new'),
          meter('w', MeterType.coldWater),
        ],
      );
      expect(result, isEmpty);
    });
  });

  group('status', () {
    final gas = meter('g', MeterType.gas, window: gasWindow);
    final reading = Reading(
      id: 'r1',
      meterId: 'g',
      takenAt: DateTime.utc(2026, 11, 30),
      value: Decimal.parse('6357.481'),
      source: ReadingSource.ocr,
    );

    SubmissionStatus status(DateTime today, {List<Submission>? sent}) =>
        submissionStatusOf(
          meter: gas,
          readings: [reading],
          submissions: sent ?? const [],
          today: today,
        )!;

    test('due inside the window, not sent outside it', () {
      final due = status(DateTime(2026, 12, 2));
      expect(due.state, SubmissionState.due);
      expect(due.windowEnd, DateTime(2026, 12, 5));
      expect(status(DateTime(2026, 11, 30)).state, SubmissionState.notSent);
    });

    test('sent once the latest reading has a submission', () {
      final s = status(
        DateTime(2026, 12, 2),
        sent: [
          Submission(
            id: 's',
            meterId: 'g',
            readingId: 'r1',
            submittedAt: DateTime(2026, 12, 2),
          ),
        ],
      );
      expect(s.state, SubmissionState.sent);
    });

    test('no reading yet', () {
      expect(
        submissionStatusOf(
          meter: gas,
          readings: const [],
          submissions: const [],
          today: DateTime(2026, 12, 2),
        )!.state,
        SubmissionState.noReading,
      );
    });

    test('suppliers take whole units', () {
      expect(submittedValue(reading.value), '6357');
      expect(submittedValue(Decimal.parse('18427')), '18427');
    });
  });
}
