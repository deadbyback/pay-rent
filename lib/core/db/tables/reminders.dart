import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A monthly reminder of a property (FR-26, FR-27).
@DataClassName('ReminderRow')
@TableIndex(name: 'reminders_property_id', columns: {#propertyId})
class Reminders extends Table with SyncColumns {
  TextColumn get propertyId => text().references(Properties, #id)();

  /// `readings` or `payment`.
  TextColumn get type => text()();

  /// 1–28: the day to read meters, or the day bills are due.
  IntColumn get dayOfMonth => integer()();

  /// Local time of day, in minutes after midnight.
  IntColumn get timeMinutes => integer()();

  BoolColumn get enabled => boolean()();
}
