import 'package:drift/drift.dart';

/// Rows changed on this device that the server has not received yet.
///
/// Filled by SQLite triggers on every synchronizable table (see
/// `sync_triggers.drift`), so repositories know nothing about sync. A row
/// changed again is re-queued with a larger [seq]: the sync service
/// removes only entries up to the `seq` it pushed, so an edit made during
/// a push is not lost.
@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  IntColumn get seq => integer().autoIncrement()();

  TextColumn get sourceTable => text().named('table_name')();

  TextColumn get rowId => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceTable, rowId},
  ];
}

/// Holds a row while the sync service applies rows received from the
/// server, so the triggers do not queue them back. Written inside the
/// same transaction, so it never outlives a failed apply.
@DataClassName('SyncApplyingRow')
class SyncApplying extends Table {
  IntColumn get id => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
