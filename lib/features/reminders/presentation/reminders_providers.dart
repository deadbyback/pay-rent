import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/reminders/data/drift_reminder_repository.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/reminders/domain/reminder_planner.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminders_providers.g.dart';

/// The current property's reminder of [type], or its defaults.
@riverpod
Future<Reminder?> reminder(Ref ref, ReminderType type) async {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) return null;
  final stored = await ref.watch(remindersProvider.future);
  return stored.where((r) => r.type == type).firstOrNull ??
      Reminder.defaults(property.id, type);
}

/// Stored reminders of the current property.
@riverpod
Stream<List<Reminder>> reminders(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const [];
    return;
  }
  yield* ref.watch(reminderRepositoryProvider).watchByProperty(property.id);
}

/// Notifications to schedule, rebuilt whenever reminders, readings,
/// submissions or bills change.
@riverpod
Future<List<PlannedNotification>> reminderPlan(Ref ref) async {
  final reminders = await ref.watch(remindersProvider.future);
  if (!reminders.any((r) => r.enabled)) return const [];
  final now = ref.watch(clockProvider).now().toLocal();
  final current = BillingPeriod.of(now.year, now.month);
  final bills = <BillingPeriod, BillInfo>{};
  for (final period in [current.previous, current, current.next]) {
    final statement = await ref.watch(statementProvider(period.key).future);
    if (statement == null || statement.lines.isEmpty) continue;
    bills[period] = (
      // What is still left to pay once something was paid.
      total: statement.isDraft ? statement.total : statement.balance,
      paid: !statement.isDraft && !statement.needsPayment,
    );
  }
  return planReminders(
    now: now,
    reminders: reminders,
    meters: await ref.watch(currentMetersProvider.future),
    readings: await ref.watch(propertyReadingsProvider.future),
    bills: bills,
    lastSubmitted: await ref.watch(lastSubmittedProvider.future),
  );
}
