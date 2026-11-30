import 'dart:async';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_router.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';
import 'package:pay_rent/features/reminders/domain/reminder_planner.dart';
import 'package:pay_rent/features/reminders/presentation/reminder_messages.dart';
import 'package:pay_rent/features/reminders/presentation/reminders_providers.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Keeps scheduled notifications in step with the data, in the app's
/// language, and opens the screen a tapped notification points to.
class ReminderSync extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  late final Future<void> _ready = _init();
  List<PlannedNotification>? _scheduled;
  Map<String, String>? _suppliers;
  String? _locale;

  @override
  void initState() {
    super.initState();
    // Starts the plugin right away, so a tap that launched the app opens
    // its screen even when no reminder is on.
    _ready.ignore();
  }

  Future<void> _init() async {
    final service = ref.read(notificationServiceProvider);
    void open(String route) => ref.read(appRouterProvider).go(route);
    try {
      await service.init(onTap: open);
      if (await service.launchRoute() case final route?) open(route);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
  }

  Future<void> _schedule(
    List<PlannedNotification> plan,
    Map<String, String> suppliers,
  ) async {
    final l10n = context.l10n;
    final meters = {
      for (final m in ref.read(allMetersProvider).value ?? const <Meter>[])
        m.id: m,
    };
    final requests = notificationRequests(
      plan,
      l10n,
      meters,
      suppliers: suppliers,
    );
    await _ready;
    await ref.read(notificationServiceProvider).replaceAll(requests);
  }

  @override
  Widget build(BuildContext context) {
    final plan = ref.watch(reminderPlanProvider).value;
    final locale = context.l10n.localeName;
    final suppliers =
        ref.watch(meterSupplierNamesProvider(locale)).value ?? const {};
    if (plan != null &&
        (plan != _scheduled ||
            locale != _locale ||
            !mapEquals(suppliers, _suppliers))) {
      _scheduled = plan;
      _locale = locale;
      _suppliers = suppliers;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_schedule(plan, suppliers));
      });
    }
    return widget.child;
  }
}
