import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// The local SQLite database, the single source of truth on the device.
///
/// Schema changes: bump [schemaVersion], run
/// `dart run drift_dev make-migrations`, then fill in the generated step.
@DriftDatabase(tables: [Properties, Meters])
class AppDatabase extends _$AppDatabase {
  new(super.e);

  /// Opens the on-device database file.
  factory open() => AppDatabase(
    driftDatabase(
      name: 'pay_rent',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
}
