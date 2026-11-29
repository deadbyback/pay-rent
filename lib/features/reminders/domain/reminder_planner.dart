import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';

/// Notifications never arrive before this time of day…
const int quietHoursEnd = 8 * 60;

/// …or after this one (docs/DESIGN.md, section 9).
const int quietHoursStart = 22 * 60;

/// How far ahead notifications are scheduled. The plan is rebuilt every
/// time the app opens or its data changes.
const planHorizonDays = 62;

/// What a notification is about, most important last.
enum ReminderKind {
  /// "Time to read your meters", on the readings day.
  readingsDue,

  /// "`Meter` reading is still missing", on the last day of the month.
  readingsMissing,

  /// "`Month` bill: `amount`", two days before the due day and on it.
  paymentDue,

  /// "`Month` bill is overdue", once, the day after the due day.
  paymentOverdue,
}

/// A month's bill as far as payment reminders care.
typedef BillInfo = ({Money total, bool paid});

/// One reminder of a planned notification.
class PlannedReminder {
  const new({
    required this.kind,
    required this.period,
    this.meterIds = const [],
    this.amount,
    this.dueDate,
  });

  final ReminderKind kind;

  /// The month the readings or the bill belong to.
  final BillingPeriod period;

  /// Meters still without a reading in [period].
  final List<String> meterIds;

  /// The bill's total, for payment reminders.
  final Money? amount;

  /// The day the bill is due, for payment reminders.
  final DateTime? dueDate;
}

/// A notification at a local wall-clock time. Reminders falling on the
/// same day are merged into one: the most important leads.
class PlannedNotification {
  const new({required this.at, required this.main, this.also = const []});

  /// Local date and time (no time zone).
  final DateTime at;
  final PlannedReminder main;
  final List<PlannedReminder> also;
}

int _clampTime(int minutes) =>
    minutes.clamp(quietHoursEnd, quietHoursStart - 1);

DateTime _at(int year, int month, int day, int minutes) =>
    DateTime(year, month, day, minutes ~/ 60, minutes % 60);

/// Meters of [meters] without a reading in [period]. Meters installed
/// after the month are left out.
List<String> metersToRead(
  BillingPeriod period,
  List<Meter> meters,
  Map<String, List<Reading>> readings,
) => [
  for (final meter in meters)
    if (!meter.isReplaced &&
        !meter.installedAt.isAfter(period.end) &&
        !(readings[meter.id] ?? const []).any(
          (r) => period.includes(r.takenAt),
        ))
      meter.id,
];

/// Plans reminder notifications from [now] (local time) for
/// [planHorizonDays] days.
///
/// [bills] holds the bills that have something to pay, by month; a month
/// missing from it gets no payment reminder.
List<PlannedNotification> planReminders({
  required DateTime now,
  required List<Reminder> reminders,
  required List<Meter> meters,
  required Map<String, List<Reading>> readings,
  required Map<BillingPeriod, BillInfo> bills,
}) {
  final until = now.add(const Duration(days: planHorizonDays));
  final today = BillingPeriod.of(now.year, now.month);
  final planned = <(DateTime, PlannedReminder)>[];
  void add(DateTime at, PlannedReminder reminder) {
    if (at.isAfter(now) && !at.isAfter(until)) planned.add((at, reminder));
  }

  for (final reminder in reminders.where((r) => r.enabled)) {
    final minutes = _clampTime(reminder.timeMinutes);
    // The previous month too: its bill is due in this one.
    for (var i = -1; i <= 2; i++) {
      var period = today;
      for (var n = 0; n < i.abs(); n++) {
        period = i < 0 ? period.previous : period.next;
      }
      switch (reminder.type) {
        case ReminderType.readings:
          if (i < 0) continue;
          final missing = metersToRead(period, meters, readings);
          if (missing.isEmpty) continue;
          add(
            _at(period.year, period.month, reminder.dayOfMonth, minutes),
            PlannedReminder(
              kind: ReminderKind.readingsDue,
              period: period,
              meterIds: missing,
            ),
          );
          if (reminder.dayOfMonth < period.end.day) {
            add(
              _at(period.year, period.month, period.end.day, minutes),
              PlannedReminder(
                kind: ReminderKind.readingsMissing,
                period: period,
                meterIds: missing,
              ),
            );
          }
        case ReminderType.payment:
          final bill = bills[period];
          if (bill == null || bill.paid) continue;
          final due = period.next;
          final dueDate = DateTime(due.year, due.month, reminder.dayOfMonth);
          for (final (offset, kind) in const [
            (-2, ReminderKind.paymentDue),
            (0, ReminderKind.paymentDue),
            (1, ReminderKind.paymentOverdue),
          ]) {
            add(
              _at(due.year, due.month, reminder.dayOfMonth + offset, minutes),
              PlannedReminder(
                kind: kind,
                period: period,
                amount: bill.total,
                dueDate: dueDate,
              ),
            );
          }
      }
    }
  }

  // One notification a day: the most important reminder leads.
  final byDay = <DateTime, List<(DateTime, PlannedReminder)>>{};
  for (final entry in planned) {
    final day = DateTime(entry.$1.year, entry.$1.month, entry.$1.day);
    byDay.putIfAbsent(day, () => []).add(entry);
  }
  final days = byDay.keys.toList()..sort();
  return [
    for (final day in days)
      () {
        final entries = byDay[day]!
          ..sort((a, b) => b.$2.kind.index.compareTo(a.$2.kind.index));
        final times = [for (final e in entries) e.$1]..sort();
        return PlannedNotification(
          at: times.first,
          main: entries.first.$2,
          also: [for (final e in entries.skip(1)) e.$2],
        );
      }(),
  ];
}
