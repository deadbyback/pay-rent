import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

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
}
