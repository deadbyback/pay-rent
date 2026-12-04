import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/statement_ids.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v9.dart' as v9;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('every migration produces the expected schema', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('v1 to v2 keeps properties and meters', () async {
    const at = '2026-11-29T00:00:00.000Z';
    const property = v1.PropertiesData(
      id: 'p1',
      createdAt: at,
      updatedAt: at,
      name: 'Flat',
      residents: 2,
      role: 'tenant',
      currency: 'UAH',
    );
    const meter = v1.MetersData(
      id: 'm1',
      createdAt: at,
      updatedAt: at,
      propertyId: 'p1',
      type: 'electricity',
      unit: 'kWh',
      digits: 5,
      fractionDigits: 0,
      installedAt: at,
      initialValue: '18427',
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.properties, property)
          ..insert(oldDb.meters, meter);
      },
      validateItems: (newDb) async {
        final properties = await newDb.select(newDb.properties).get();
        expect(properties.single.name, 'Flat');

        final meters = await newDb.select(newDb.meters).get();
        expect(meters.single.initialValue, '18427');
        expect(meters.single.initialValueNight, isNull);
        expect(await newDb.select(newDb.meterSchemes).get(), isEmpty);
      },
    );
  });

  test(
    'v9 to v10 moves payments into rows and derives statement ids',
    () async {
      const at = '2026-12-01T10:00:00.000Z';
      const paidDay = '2026-12-03T00:00:00.000Z';
      await verifier.testWithDataIntegrity(
        oldVersion: 9,
        newVersion: 10,
        createOld: v9.DatabaseAtV9.new,
        createNew: v10.DatabaseAtV10.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch
            ..insert(
              oldDb.properties,
              const v9.PropertiesData(
                id: 'p1',
                createdAt: at,
                updatedAt: at,
                name: 'Flat',
                residents: 1,
                role: 'tenant',
                currency: 'UAH',
              ),
            )
            ..insert(
              oldDb.charges,
              const v9.ChargesData(
                id: 'c1',
                createdAt: at,
                updatedAt: at,
                propertyId: 'p1',
                kind: 'fixed',
                zone: 'all',
                title: 'Rent',
                activeMonths: 4095,
              ),
            )
            ..insert(
              oldDb.statements,
              const v9.StatementsData(
                id: 's-paid',
                createdAt: at,
                updatedAt: at,
                propertyId: 'p1',
                period: '2026-11',
                status: 'paid',
                totalMinor: 1000,
                closedAt: at,
                paidAt: paidDay,
                paidMinor: 1200,
              ),
            )
            ..insert(
              oldDb.statements,
              const v9.StatementsData(
                id: 's-draft',
                createdAt: at,
                updatedAt: at,
                propertyId: 'p1',
                period: '2026-12',
                status: 'draft',
              ),
            )
            ..insert(
              oldDb.statementLines,
              const v9.StatementLinesData(
                id: 'l1',
                createdAt: at,
                updatedAt: at,
                statementId: 's-paid',
                chargeId: 'c1',
                position: 0,
                title: 'Rent',
                kind: 'fixed',
                unit: 'month',
                adjustmentMinor: 0,
              ),
            );
        },
        validateItems: (newDb) async {
          final november = StatementIds.of('p1', '2026-11');
          final december = StatementIds.of('p1', '2026-12');
          final statements = {
            for (final s in await newDb.select(newDb.statements).get())
              s.id: s.status,
          };
          expect(statements, {november: 'closed', december: 'draft'});

          final line = await newDb.select(newDb.statementLines).getSingle();
          expect(line.statementId, november);

          final payment = await newDb.select(newDb.payments).getSingle();
          expect(
            (payment.statementId, payment.paidAt, payment.amountMinor),
            (november, paidDay, 1200),
          );

          final queued = await newDb.select(newDb.syncOutbox).get();
          expect(
            {for (final row in queued) (row.tableName$, row.rowId)},
            {
              ('properties', 'p1'),
              ('charges', 'c1'),
              ('statements', november),
              ('statements', december),
              ('statement_lines', 'l1'),
              ('payments', payment.id),
            },
          );
        },
      );
    },
  );
}
