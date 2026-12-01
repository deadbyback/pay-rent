import 'package:intl/intl.dart' show DateFormat;
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';
import 'package:pay_rent/features/reminders/domain/reminder_planner.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

extension on AppLocalizations {
  /// A month inside a sentence: `November 2026`, `листопад 2026`.
  String inlinePeriod(BillingPeriod period) {
    final name = periodName(period);
    return localeName == 'en' ? name : name.toLowerCase();
  }

  String _title(
    PlannedReminder r,
    Map<String, Meter> meters,
    Map<String, String> suppliers,
  ) => switch (r.kind) {
    ReminderKind.submissionOpen when r.meterIds.length == 1 =>
      notifySubmitTitle(suppliers[r.meterIds.single] ?? ''),
    ReminderKind.submissionOpen => notifySubmitManyTitle(r.meterIds.length),
    ReminderKind.submissionClosing when r.meterIds.length == 1 =>
      notifySubmitLastDayTitle(suppliers[r.meterIds.single] ?? ''),
    ReminderKind.submissionClosing => notifySubmitLastDayManyTitle(
      r.meterIds.length,
    ),
    ReminderKind.readingsDue => notifyReadingsDueTitle,
    ReminderKind.readingsMissing when r.meterIds.length == 1 =>
      notifyReadingMissingTitle(switch (meters[r.meterIds.single]) {
        final m? => meterTypeName(m.type),
        null => '',
      }),
    ReminderKind.readingsMissing => notifyReadingsMissingTitle(
      r.meterIds.length,
    ),
    ReminderKind.paymentDue => notifyPaymentTitle(
      inlinePeriod(r.period),
      MoneyFormat(localeName).format(r.amount!),
    ),
    ReminderKind.paymentOverdue => notifyOverdueTitle(inlinePeriod(r.period)),
  };

  String _body(PlannedReminder r, DateTime day) {
    final dates = DateFormat.MMMd(localeName);
    return switch (r.kind) {
      ReminderKind.readingsDue => notifyReadingsDueBody(
        periodName(r.period),
        r.meterIds.length,
      ),
      ReminderKind.readingsMissing => notifyReadingsMissingBody,
      ReminderKind.submissionOpen => notifySubmitBody(dates.format(r.dueDate!)),
      ReminderKind.submissionClosing => notifySubmitLastDayBody,
      ReminderKind.paymentDue
          when DateTime(r.dueDate!.year, r.dueDate!.month, r.dueDate!.day) ==
              day =>
        notifyPaymentDueToday,
      ReminderKind.paymentDue => notifyPaymentDueOn(dates.format(r.dueDate!)),
      ReminderKind.paymentOverdue => notifyOverdueBody(
        MoneyFormat(localeName).format(r.amount!),
        dates.format(r.dueDate!),
      ),
    };
  }
}

String _route(PlannedReminder r) => switch (r.kind) {
  ReminderKind.readingsMissing when r.meterIds.length == 1 =>
    AppRoutes.readingNew(r.meterIds.single),
  ReminderKind.readingsDue || ReminderKind.readingsMissing => AppRoutes.month,
  ReminderKind.submissionOpen || ReminderKind.submissionClosing
      when r.meterIds.length == 1 =>
    AppRoutes.meterDetail(r.meterIds.single),
  ReminderKind.submissionOpen ||
  ReminderKind.submissionClosing => AppRoutes.meters,
  ReminderKind.paymentDue ||
  ReminderKind.paymentOverdue => AppRoutes.bill(r.period.key),
};

/// Buttons under the notification: a shortcut to what it asks for, when
/// there is one, and "Remind tomorrow".
List<NotificationAction> _actions(PlannedReminder r, AppLocalizations l10n) => [
  switch (r.kind) {
    ReminderKind.readingsDue || ReminderKind.readingsMissing
        when r.meterIds.length == 1 =>
      NotificationAction.open(
        id: 'scan',
        label: l10n.notifyActionScan,
        route: AppRoutes.readingNew(r.meterIds.single, scan: true),
      ),
    ReminderKind.paymentDue ||
    ReminderKind.paymentOverdue => NotificationAction.open(
      id: 'pay',
      label: l10n.notifyActionPay,
      route: AppRoutes.bill(r.period.key, pay: true),
    ),
    _ => null,
  },
  NotificationAction.snooze(label: l10n.notifyActionSnooze),
].nonNulls.toList();

/// Turns planned notifications into localized requests. [suppliers]
/// holds supplier names by meter id.
List<NotificationRequest> notificationRequests(
  List<PlannedNotification> plan,
  AppLocalizations l10n,
  Map<String, Meter> meters, {
  Map<String, String> suppliers = const {},
}) => [
  for (final (i, n) in plan.indexed)
    () {
      final day = DateTime(n.at.year, n.at.month, n.at.day);
      final payment = n.main.kind.index >= ReminderKind.paymentDue.index;
      return NotificationRequest(
        // Every plan replaces the previous one, so ids only need to be
        // unique within it.
        id: i + 1,
        at: n.at,
        title: l10n._title(n.main, meters, suppliers),
        body: [
          l10n._body(n.main, day),
          for (final other in n.also)
            l10n.notifyAlso(l10n._title(other, meters, suppliers)),
        ].join('\n'),
        channel: payment
            ? NotificationChannel.payments
            : NotificationChannel.readings,
        channelName: payment
            ? l10n.notificationChannelPayments
            : l10n.notificationChannelReadings,
        route: _route(n.main),
        actions: _actions(n.main, l10n),
      );
    }(),
];
