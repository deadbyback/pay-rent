import 'package:drift/drift.dart';

/// Columns shared by every synchronizable table.
///
/// * `id`: client-generated UUID v7, so rows can be created offline.
/// * `updated_at`: change cursor for push/pull sync.
/// * `deleted_at`: soft delete, so deletions also sync.
mixin SyncColumns on Table {
  TextColumn get id => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
