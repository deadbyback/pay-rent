import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/reminders/data/drift_reminder_repository.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/reminders/presentation/reminders_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Reminder settings of the current property (FR-26, FR-27).
class RemindersScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final readings = ref.watch(reminderProvider(ReminderType.readings));
    final payment = ref.watch(reminderProvider(ReminderType.payment));
    final submission = ref
        .watch(reminderProvider(ReminderType.submission))
        .value;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: switch ((readings, payment)) {
        (AsyncData(value: final r?), AsyncData(value: final p?)) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _ReminderSection(
              reminder: r,
              title: l10n.reminderReadings,
              body: l10n.reminderReadingsBody,
              dayLabel: l10n.reminderDay,
            ),
            const Divider(height: 32),
            _ReminderSection(
              reminder: p,
              title: l10n.reminderPayment,
              body: l10n.reminderPaymentBody,
              dayLabel: l10n.reminderDueDay,
            ),
            if (submission != null) ...[
              const Divider(height: 32),
              _ReminderSection(
                reminder: submission,
                title: l10n.reminderSubmission,
                body: l10n.reminderSubmissionBody,
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Text(
                l10n.remindersQuietHours,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        (AsyncData(value: null), _) => EmptyState(
          icon: Symbols.home_rounded,
          title: l10n.monthEmptyTitle,
          message: l10n.monthEmptyBody,
          action: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.onboarding),
            icon: const Icon(Symbols.add_home_rounded),
            label: Text(l10n.propertyAdd),
          ),
        ),
        (AsyncError(), _) || (_, AsyncError()) => EmptyState(
          icon: Symbols.error_rounded,
          title: l10n.errorGeneric,
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _ReminderSection extends ConsumerWidget {
  const new({
    required this.reminder,
    required this.title,
    required this.body,
    this.dayLabel,
  });

  final Reminder reminder;
  final String title;
  final String body;

  /// `null` when the days come from elsewhere, as for submissions.
  final String? dayLabel;

  String get _key => 'reminders.${reminder.type.dbName}';

  Future<void> _save(WidgetRef ref, Reminder updated) =>
      ref.read(reminderRepositoryProvider).save(updated);

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    await _save(ref, reminder.copyWith(enabled: on));
    if (!on) return;
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    if (!granted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.remindersPermissionDenied)),
      );
    }
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: reminder.timeMinutes ~/ 60,
        minute: reminder.timeMinutes % 60,
      ),
    );
    if (picked == null) return;
    await _save(
      ref,
      reminder.copyWith(timeMinutes: picked.hour * 60 + picked.minute),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = TimeOfDay(
      hour: reminder.timeMinutes ~/ 60,
      minute: reminder.timeMinutes % 60,
    );
    return Column(
      children: [
        SwitchListTile(
          key: Key('$_key.enabled'),
          title: Text(title),
          subtitle: Text(body),
          value: reminder.enabled,
          onChanged: (on) => _toggle(context, ref, on),
        ),
        if (reminder.enabled) ...[
          if (dayLabel case final dayLabel?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: DropdownButtonFormField<int>(
                key: Key('$_key.day'),
                initialValue: reminder.dayOfMonth,
                decoration: InputDecoration(labelText: dayLabel),
                items: [
                  for (var day = 1; day <= Reminder.maxDay; day++)
                    DropdownMenuItem(value: day, child: Text('$day')),
                ],
                onChanged: (day) {
                  if (day != null) {
                    unawaited(_save(ref, reminder.copyWith(dayOfMonth: day)));
                  }
                },
              ),
            ),
          ListTile(
            key: Key('$_key.time'),
            leading: const Icon(Symbols.schedule_rounded),
            title: Text(l10n.reminderTime),
            trailing: Text(time.format(context)),
            onTap: () => _pickTime(context, ref),
          ),
        ],
      ],
    );
  }
}
