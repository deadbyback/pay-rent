import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftPropertyRepository repository;

  const draft = PropertyDraft(
    name: 'Kyiv flat',
    role: PropertyRole.tenant,
    residents: 2,
  );

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 11, 29, 10));
    repository = DriftPropertyRepository(db, SequentialIdGenerator(), clock);
  });

  tearDown(() => db.close());

  test('create assigns an id and stores all fields', () async {
    final created = await repository.create(
      draft.copyWith(address: 'Khreshchatyk 1', areaM2: Decimal.parse('54.3')),
    );

    expect(created.id, 'id-1');
    expect(await repository.findById('id-1'), created);
    expect(created.areaM2, Decimal.parse('54.3'));
  });

  test('create sets created_at and updated_at for sync', () async {
    await repository.create(draft);

    final row = await db.select(db.properties).getSingle();
    expect(row.createdAt, clock.current);
    expect(row.updatedAt, clock.current);
    expect(row.deletedAt, isNull);
  });

  test('update changes fields and bumps updated_at only', () async {
    final created = await repository.create(draft);
    final createdAt = clock.current;
    clock.current = createdAt.add(const Duration(hours: 1));

    await repository.update(created.copyWith(name: 'Lviv flat'));

    expect((await repository.findById(created.id))?.name, 'Lviv flat');
    final row = await db.select(db.properties).getSingle();
    expect(row.createdAt, createdAt);
    expect(row.updatedAt, clock.current);
  });

  test('delete is soft: the row stays with deleted_at', () async {
    final created = await repository.create(draft);
    clock.current = clock.current.add(const Duration(minutes: 5));

    await repository.delete(created.id);

    expect(await repository.findById(created.id), isNull);
    final row = await db.select(db.properties).getSingle();
    expect(row.deletedAt, clock.current);
    expect(row.updatedAt, clock.current);
  });

  test('watchAll emits live properties, oldest first', () async {
    final first = await repository.create(draft);
    clock.current = clock.current.add(const Duration(seconds: 1));
    final second = await repository.create(draft.copyWith(name: 'Dacha'));
    await repository.delete(first.id);

    expect(await repository.watchAll().first, [second]);
  });
}
