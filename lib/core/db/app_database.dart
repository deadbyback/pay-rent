import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/db/app_database.steps.dart';
import 'package:pay_rent/core/db/tables/charges.dart';
import 'package:pay_rent/core/db/tables/meter_schemes.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/payments.dart';
import 'package:pay_rent/core/db/tables/photos.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/readings.dart';
import 'package:pay_rent/core/db/tables/reminders.dart';
import 'package:pay_rent/core/db/tables/statement_lines.dart';
import 'package:pay_rent/core/db/tables/statements.dart';
import 'package:pay_rent/core/db/tables/submissions.dart';
import 'package:pay_rent/core/db/tables/sync_outbox.dart';
import 'package:pay_rent/core/db/tables/tariff_rates.dart';
import 'package:pay_rent/core/ids/statement_ids.dart';
import 'package:pay_rent/core/transactions/transaction_runner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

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
    Payments,
    Reminders,
    Submissions,
    SyncOutbox,
    SyncApplying,
  ],
  include: {'sync_triggers.drift'},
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

  /// Tables that sync with the server, parents before children: the
  /// order rows are pushed and applied in (BACKEND.md §7.3).
  static const syncedTables = [
    'properties',
    'photos',
    'meters',
    'meter_schemes',
    'readings',
    'charges',
    'tariff_rates',
    'statements',
    'statement_lines',
    'payments',
    'reminders',
    'submissions',
  ];

  /// Device-only tables that a backup restore must not copy.
  static const localTables = {'sync_outbox', 'sync_applying'};

  @override
  int get schemaVersion => 11;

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
      from9To10: (m, schema) async {
        // Ids derived from property and month (BACKEND.md §7.5).
        await _rekeyStatements();
        // The paid sum moves to one payment row per statement.
        await m.createTable(schema.payments);
        await m.createIndex(schema.paymentsStatementId);
        final paid = await customSelect(
          'SELECT id, paid_minor, COALESCE(paid_at, closed_at, updated_at) '
          'AS day, updated_at FROM statements WHERE paid_minor > 0',
        ).get();
        for (final row in paid) {
          await customStatement(
            'INSERT INTO payments (id, statement_id, paid_at, amount_minor, '
            'created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
            [
              const Uuid().v7(),
              row.read<String>('id'),
              row.read<String>('day'),
              row.read<int>('paid_minor'),
              row.read<String>('updated_at'),
              row.read<String>('updated_at'),
            ],
          );
        }
        // "paid" is now derived from the payments.
        await m.alterTable(
          TableMigration(
            schema.statements,
            columnTransformer: {
              schema.statements.status: const CustomExpression<String>(
                "CASE status WHEN 'paid' THEN 'closed' ELSE status END",
              ),
            },
          ),
        );
        await m.createTable(schema.syncOutbox);
        await m.createTable(schema.syncApplying);
        for (final trigger in schema.entities.whereType<Trigger>()) {
          await m.createTrigger(trigger);
        }
        // Nothing has reached a server yet: every row waits to be pushed.
        for (final table in syncedTables) {
          await customStatement(
            'INSERT OR IGNORE INTO sync_outbox (table_name, row_id) '
            "SELECT '$table', id FROM \"$table\"",
          );
        }
      },
      from10To11: (m, schema) async {
        await m.addColumn(schema.meters, schema.meters.initialPhotoId);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Gives every statement the id [StatementIds] derives for its month.
  Future<void> _rekeyStatements() async {
    final rows = await customSelect(
      'SELECT id, property_id, period FROM statements ORDER BY created_at',
    ).get();
    final taken = {for (final row in rows) row.read<String>('id')};
    for (final row in rows) {
      final old = row.read<String>('id');
      final id = StatementIds.of(
        row.read<String>('property_id'),
        row.read<String>('period'),
      );
      // A duplicate month keeps its random id; the first one wins.
      if (id == old || taken.contains(id)) continue;
      taken.add(id);
      await customStatement(
        'UPDATE statement_lines SET statement_id = ? WHERE statement_id = ?',
        [id, old],
      );
      await customStatement('UPDATE statements SET id = ? WHERE id = ?', [
        id,
        old,
      ]);
    }
  }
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
