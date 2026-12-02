import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/db/app_database.steps.dart';
import 'package:pay_rent/core/db/tables/charges.dart';
import 'package:pay_rent/core/db/tables/meter_schemes.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/photos.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/readings.dart';
import 'package:pay_rent/core/db/tables/reminders.dart';
import 'package:pay_rent/core/db/tables/statement_lines.dart';
import 'package:pay_rent/core/db/tables/statements.dart';
import 'package:pay_rent/core/db/tables/submissions.dart';
import 'package:pay_rent/core/db/tables/tariff_rates.dart';
import 'package:pay_rent/core/transactions/transaction_runner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// The local SQLite database, the single source of truth on the device.
///
/// Schema changes: bump [schemaVersion], run
/// `dart run drift_dev make-migrations`, then fill in the generated step.
@DriftDatabase(
  tables: [
    Properties,
    Meters,
    MeterSchemes,
    Photos,
    Readings,
    Charges,
    TariffRates,
    Statements,
    StatementLines,
    Reminders,
    Submissions,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  /// Opens the on-device database file.
  factory open() => AppDatabase(
    LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      // SQLite runs in a background isolate so queries never block the UI.
      return NativeDatabase.createInBackground(
        File(p.join(directory.path, 'pay_rent.sqlite')),
      );
    }),
  );

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.addColumn(schema.meters, schema.meters.initialValueNight);
        await m.createTable(schema.meterSchemes);
        await m.createIndex(schema.meterSchemesMeterId);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.photos);
        await m.createTable(schema.readings);
        await m.createIndex(schema.readingsMeterId);
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.charges);
        await m.createTable(schema.tariffRates);
        await m.createIndex(schema.chargesPropertyId);
        await m.createIndex(schema.tariffRatesChargeId);
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.statements);
        await m.createTable(schema.statementLines);
        await m.createIndex(schema.statementsPropertyId);
        await m.createIndex(schema.statementLinesStatementId);
      },
      from5To6: (m, schema) async {
        await m.createTable(schema.reminders);
        await m.createIndex(schema.remindersPropertyId);
      },
      from6To7: (m, schema) async {
        final meters = schema.meters;
        for (final column in [
          meters.supplierId,
          meters.supplierName,
          meters.supplierAccount,
          meters.supplierLink,
          meters.submitFromDay,
          meters.submitToDay,
        ]) {
          await m.addColumn(meters, column);
        }
        await m.createTable(schema.submissions);
        await m.createIndex(schema.submissionsMeterId);
      },
      from7To8: (m, schema) async {
        await m.addColumn(schema.properties, schema.properties.regionCode);
        await m.addColumn(schema.properties, schema.properties.city);
      },
      from8To9: (m, schema) async {
        await m.addColumn(schema.charges, schema.charges.annualCapacity);
      },
    ),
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

/// [TransactionRunner] backed by a Drift transaction. Repository calls made
/// inside [run] join the transaction automatically.
class DriftTransactionRunner implements TransactionRunner {
  const new(this._db);

  final AppDatabase _db;

  @override
  Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);
}

@Riverpod(keepAlive: true)
TransactionRunner transactionRunner(Ref ref) =>
    DriftTransactionRunner(ref.watch(appDatabaseProvider));
