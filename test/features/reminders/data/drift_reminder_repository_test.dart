import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/reminders/data/drift_reminder_repository.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftReminderRepository reminders;
  late Property property;

  setUp(() async {
    db = createTestDatabase();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.own));
    reminders = DriftReminderRepository(db, ids, clock);
  });

  tearDown(() => db.close());

  test('save creates one reminder per type and then updates it', () async {
    final readings = Reminder.defaults(property.id, ReminderType.readings);
    await reminders.save(readings.copyWith(enabled: true));
    await reminders.save(
      readings.copyWith(enabled: true, dayOfMonth: 28, timeMinutes: 1200),
    );
    await reminders.save(Reminder.defaults(property.id, ReminderType.payment));

    final stored = await reminders.watchByProperty(property.id).first;
    expect(stored.map((r) => r.type), [
      ReminderType.readings,
      ReminderType.payment,
    ]);
    final first = stored.first;
    expect(
      (first.dayOfMonth, first.timeMinutes, first.enabled),
      (28, 1200, true),
    );
    expect(stored.last.enabled, isFalse);
  });

  test('days that not every month has are refused', () {
    expect(
      () => reminders.save(
        Reminder.defaults(
          property.id,
          ReminderType.readings,
        ).copyWith(dayOfMonth: 31),
      ),
      throwsRangeError,
    );
  });

  test('defaults are off, at 9:00', () {
    final payment = Reminder.defaults('p', ReminderType.payment);
    expect(
      (payment.enabled, payment.timeMinutes, payment.dayOfMonth),
      (false, 540, 10),
    );
  });
}
