import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/reminders/data/drift_reminder_repository.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Property property;
  late Meter water;
  late FakeNotificationService notifications;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    notifications = FakeNotificationService();
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    water = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
      ),
    );
  });

  tearDown(() => db.close());

  List<String> titles() => [for (final r in notifications.latest) r.title];

  testWidgets('turning on the readings reminder schedules notifications', (
    tester,
  ) async {
    await tester.pumpApp(database: db, notifications: notifications);
    expect(notifications.latest, isEmpty);

    await tester.tapAndSettle(find.text('More'));
    await tester.tapKey('settings.reminders');
    expect(find.text('Read the meters'), findsOneWidget);
    expect(find.byKey(const Key('reminders.readings.day')), findsNothing);

    await tester.tapKey('reminders.readings.enabled');
    expect(notifications.permissionRequests, 1);
    expect(find.byKey(const Key('reminders.readings.day')), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);

    // Now is November 29: the 25th has passed, the 30th is ahead.
    expect(titles(), [
      'Cold water reading is still missing',
      'Time to read your meters',
      'Cold water reading is still missing',
      'Time to read your meters',
    ]);
    final first = notifications.latest.first;
    expect(first.at, DateTime(2026, 11, 30, 9));
    expect(first.route, '/meters/${water.id}/readings/new');
    expect(first.channel, NotificationChannel.readings);
    expect(first.channelName, 'Meter readings');
    expect(notifications.latest[1].body, 'December 2026: 1 meter to read');
    // One meter: a button straight to its camera, and snoozing.
    expect(
      [for (final a in first.actions) (a.label, a.route)],
      [
        ('Scan', '/meters/${water.id}/readings/new?scan=1'),
        ('Remind tomorrow', null),
      ],
    );

    // A reading taken this month drops this month's reminder.
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 29),
        value: Decimal.one,
      ),
    );
    await tester.pumpAndSettle();
    expect(notifications.latest.first.at, DateTime(2026, 12, 25, 9));

    await tester.tapAndSettle(find.text('25'));
    await tester.tapAndSettle(find.text('20').last);
    expect(notifications.latest.first.at, DateTime(2026, 12, 20, 9));
  });

  testWidgets('a payment reminder names the month and its amount', (
    tester,
  ) async {
    await DriftChargeRepository(db, ids, clock).create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Rent',
        price: Decimal.parse('12000'),
        validFrom: DateTime.utc(2026, 8),
      ),
    );
    await DriftReminderRepository(db, ids, clock).save(
      Reminder.defaults(
        property.id,
        ReminderType.payment,
      ).copyWith(enabled: true),
    );
    await tester.pumpApp(
      database: db,
      notifications: notifications,
      preferences: {SharedPrefsSettingsRepository.languageKey: 'uk'},
    );

    final first = notifications.latest.first;
    expect(first.title, 'Рахунок за листопад 2026: 12\u202F000,00\u202F₴');
    expect(first.body, 'Сплатити до 10 груд.');
    expect(first.at, DateTime(2026, 12, 8, 9));
    expect(first.route, '/bills/2026-11');
    expect(first.channel, NotificationChannel.payments);
    expect(first.channelName, 'Платежі');
    expect(
      [for (final a in first.actions) (a.label, a.route)],
      [('Позначити оплату', '/bills/2026-11?pay=1'), ('Нагадати завтра', null)],
    );
  });

  testWidgets('tapping a notification opens its screen', (tester) async {
    await tester.pumpApp(database: db, notifications: notifications);
    notifications.onTap!('/bills/2026-11');
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(const Key('statement.total')), findsNothing);
  });

  testWidgets('a notification that launched the app opens its screen', (
    tester,
  ) async {
    notifications.launch = '/reminders';
    await tester.pumpApp(database: db, notifications: notifications);
    expect(find.text('Reminders'), findsOneWidget);
  });

  testWidgets('a denied permission is explained', (tester) async {
    notifications.permissionGranted = false;
    await tester.pumpApp(database: db, notifications: notifications);
    await tester.tapAndSettle(find.text('More'));
    await tester.tapKey('settings.reminders');
    await tester.tapKey('reminders.payment.enabled');
    expect(
      find.text(
        'Notifications are off for Pay Rent. Turn them on in Android settings.',
      ),
      findsOneWidget,
    );
  });
}
