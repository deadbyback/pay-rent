import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A month's bill of a property (FR-18, FR-19). A draft row exists only
/// once the month has adjustments; closing stores a snapshot of its lines.
@DataClassName('StatementRow')
@TableIndex(name: 'statements_property_id', columns: {#propertyId})
class Statements extends Table with SyncColumns {
  TextColumn get propertyId => text().references(Properties, #id)();

  /// `YYYY-MM`.
  TextColumn get period => text().withLength(min: 7, max: 7)();

  /// `draft`, `closed` or `paid`.
  TextColumn get status => text()();

  /// Total in kopiykas, fixed when the month is closed.
  IntColumn get totalMinor => integer().nullable()();

  DateTimeColumn get closedAt => dateTime().nullable()();

  /// Calendar day of the payment (UTC midnight).
  DateTimeColumn get paidAt => dateTime().nullable()();

  IntColumn get paidMinor => integer().nullable()();
}
