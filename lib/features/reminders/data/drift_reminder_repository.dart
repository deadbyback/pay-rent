import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/reminders/domain/reminder.dart';
import 'package:pay_rent/features/reminders/domain/reminder_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_reminder_repository.g.dart';

class DriftReminderRepository implements ReminderRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  @override
  Stream<List<Reminder>> watchByProperty(String propertyId) =>
      (_db.select(_db.reminders)
            ..where(
              (r) => r.propertyId.equals(propertyId) & r.deletedAt.isNull(),
            )
            ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                Reminder(
                  id: row.id,
                  propertyId: row.propertyId,
                  type: ReminderType.fromDbName(row.type),
                  dayOfMonth: row.dayOfMonth,
                  timeMinutes: row.timeMinutes,
                  enabled: row.enabled,
                ),
            ],
          );

  @override
  Future<void> save(Reminder reminder) => _db.transaction(() async {
    if (reminder.dayOfMonth < 1 || reminder.dayOfMonth > Reminder.maxDay) {
      throw RangeError.range(reminder.dayOfMonth, 1, Reminder.maxDay);
    }
    final now = _clock.now();
    final existing =
        await (_db.select(_db.reminders)..where(
              (r) =>
                  r.propertyId.equals(reminder.propertyId) &
                  r.type.equals(reminder.type.dbName) &
                  r.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    final fields = RemindersCompanion(
      dayOfMonth: Value(reminder.dayOfMonth),
      timeMinutes: Value(reminder.timeMinutes),
      enabled: Value(reminder.enabled),
      updatedAt: Value(now),
    );
    if (existing != null) {
      await (_db.update(
        _db.reminders,
      )..where((r) => r.id.equals(existing.id))).write(fields);
      return;
    }
    await _db
        .into(_db.reminders)
        .insert(
          fields.copyWith(
            id: Value(_ids.newId()),
            propertyId: Value(reminder.propertyId),
            type: Value(reminder.type.dbName),
            createdAt: Value(now),
          ),
        );
  });
}

@Riverpod(keepAlive: true)
ReminderRepository reminderRepository(Ref ref) => DriftReminderRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
