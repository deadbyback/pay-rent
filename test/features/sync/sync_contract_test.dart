import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/sync/data/sync_tables.dart';
import 'package:yaml/yaml.dart';

import '../../helpers/test_database.dart';

/// `api/openapi.yaml` is a copy of the server's contract (`api/VERSION`
/// names its tag). The app's table list has to agree with its row schemas.
void main() {
  final contract =
      loadYaml(File('api/openapi.yaml').readAsStringSync()) as YamlMap;
  final schemas = (contract['components'] as YamlMap)['schemas'] as YamlMap;

  String schemaName(String table) {
    final singular = switch (table) {
      'properties' => 'Property',
      'photos' => 'Photo',
      'meters' => 'Meter',
      'meter_schemes' => 'MeterScheme',
      'readings' => 'Reading',
      'charges' => 'Charge',
      'tariff_rates' => 'TariffRate',
      'statements' => 'Statement',
      'statement_lines' => 'StatementLine',
      'payments' => 'Payment',
      'reminders' => 'Reminder',
      'submissions' => 'Submission',
      _ => throw ArgumentError(table),
    };
    return '${singular}Row';
  }

  test('the contract copy names its version', () {
    final version = File('api/VERSION').readAsStringSync().trim();
    expect(version, matches(RegExp(r'^api-v\d+\.\d+\.\d+$')));
    expect(
      (contract['info'] as YamlMap)['version'],
      version.substring('api-v'.length),
    );
  });

  test('every table has a row schema with the same columns', () {
    for (final table in syncTables) {
      final schema = schemas[schemaName(table.name)] as YamlMap;
      final properties = schema['properties'] as YamlMap;
      final required = (schema['required'] as YamlList).toSet();
      final expected = {
        'id',
        for (final c in table.columns) c.name,
        'created_at',
        'updated_at',
        'deleted_at',
      };
      expect(properties.keys.toSet(), expected, reason: table.name);
      expect(required, expected, reason: '${table.name} required');
    }
    expect(syncTables.map((t) => t.name), [
      for (final name in (schemas['SyncTable'] as YamlMap)['enum'] as YamlList)
        name,
    ]);
  });

  test('columns are nullable where the schema says so', () {
    bool nullable(YamlMap property) {
      final type = property['type'];
      if (type is YamlList) return type.contains('null');
      final options = property['oneOf'];
      return options is YamlList &&
          options.any((o) => (o as YamlMap)['type'] == 'null');
    }

    for (final table in syncTables) {
      final properties =
          (schemas[schemaName(table.name)] as YamlMap)['properties'] as YamlMap;
      for (final column in table.columns) {
        expect(
          nullable(properties[column.name] as YamlMap),
          column.nullable,
          reason: '${table.name}.${column.name}',
        );
      }
    }
  });

  test(
    'the tables are the database columns, minus the phone-only ones',
    () async {
      final db = createTestDatabase();
      addTearDown(db.close);
      for (final table in syncTables) {
        final info = await db
            .customSelect('PRAGMA table_info("${table.name}")')
            .get();
        final local = {for (final r in info) r.read<String>('name')};
        final wire = {
          'id',
          for (final c in table.columns) c.name,
          'created_at',
          'updated_at',
          'deleted_at',
        };
        expect(
          local.difference(wire),
          table.localDefaults.keys.toSet(),
          reason: '${table.name}: columns only the phone has',
        );
        expect(wire.difference(local), isEmpty, reason: table.name);
      }
      expect(AppDatabase.syncedTables, syncTables.map((t) => t.name));
    },
  );
}
