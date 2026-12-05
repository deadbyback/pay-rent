import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPropertyRepository properties;

  setUp(() {
    db = createTestDatabase();
    properties = DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    );
  });

  tearDown(() => db.close());

  Future<List<(String, String, int)>> outbox() async => [
    for (final row in await (db.select(
      db.syncOutbox,
    )..orderBy([(o) => OrderingTerm.asc(o.seq)])).get())
      (row.sourceTable, row.rowId, row.seq),
  ];

  const draft = PropertyDraft(name: 'Flat', role: PropertyRole.tenant);

  test('every synced table queues its changes', () async {
    final triggers = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'")
        .map((row) => row.read<String>('name'))
        .get();
    expect(triggers.toSet(), {
      for (final table in AppDatabase.syncedTables) ...[
        '${table}_outbox_insert',
        '${table}_outbox_update',
      ],
    });
  });

  test('an edit re-queues the row after a newer change', () async {
    final flat = await properties.create(draft);
    final first = (await outbox()).single;
    expect((first.$1, first.$2), ('properties', flat.id));

    await properties.create(draft.copyWith(name: 'Dacha'));
    await properties.update(flat.copyWith(name: 'Home'));
    final queued = await outbox();
    expect(queued, hasLength(2));
    // The flat moved behind the dacha, with a larger seq than before.
    expect(queued.last.$2, flat.id);
    expect(queued.last.$3, greaterThan(first.$3));
  });

  test('rows applied from the server are not queued', () async {
    await db.transaction(() async {
      await db
          .into(db.syncApplying)
          .insert(SyncApplyingCompanion.insert(id: const Value(1)));
      await properties.create(draft);
      await db.delete(db.syncApplying).go();
    });
    expect(await outbox(), isEmpty);
  });
}
