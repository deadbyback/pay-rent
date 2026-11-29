import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A photo file kept as evidence of a reading.
@DataClassName('PhotoRow')
class Photos extends Table with SyncColumns {
  /// Path relative to the app's photo directory, so backups can move it.
  TextColumn get path => text()();

  /// SHA-256 of the file in hex: proves the photo was not changed.
  TextColumn get sha256 => text()();

  DateTimeColumn get takenAt => dateTime()();
}
