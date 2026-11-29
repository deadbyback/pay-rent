import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftMeterRepository repository;
  late Property property;

  setUp(() async {
    db = createTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 11, 29, 10));
    final ids = SequentialIdGenerator();
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.own));
    repository = DriftMeterRepository(db, ids, clock);
  });

  tearDown(() => db.close());

  MeterDraft draftFor(MeterType type) => MeterDraft.defaultsFor(
    propertyId: property.id,
    type: type,
    installedAt: DateTime.utc(2024, 3),
    initialValue: Decimal.parse('142.371'),
  );

  test('defaults follow the meter type', () {
    final water = draftFor(MeterType.coldWater);
    final power = draftFor(MeterType.electricity);

    expect((water.unit, water.digits, water.fractionDigits), ('m3', 5, 3));
    expect((power.unit, power.digits, power.fractionDigits), ('kWh', 5, 0));
  });

  test('create round-trips every field, including exact decimals', () async {
    final created = await repository.create(
      draftFor(MeterType.hotWater).copyWith(serial: 'SN-001'),
    );

    final found = await repository.findById(created.id);
    expect(found, created);
    expect(found?.initialValue, Decimal.parse('142.371'));
    expect(found?.type, MeterType.hotWater);
  });

  test('stores the type by its stable database name', () async {
    await repository.create(draftFor(MeterType.coldWater));

    final row = await db.select(db.meters).getSingle();
    expect(row.type, 'cold_water');
  });

  test('watchByProperty lists only live meters of that property', () async {
    final water = await repository.create(draftFor(MeterType.coldWater));
    clock.current = clock.current.add(const Duration(seconds: 1));
    final gas = await repository.create(draftFor(MeterType.gas));
    await repository.delete(water.id);

    expect(await repository.watchByProperty(property.id).first, [gas]);
    expect(await repository.watchByProperty('other').first, isEmpty);
  });

  test('update records the replacement meter', () async {
    final old = await repository.create(draftFor(MeterType.electricity));
    final replacement = await repository.create(
      draftFor(MeterType.electricity),
    );

    await repository.update(old.copyWith(replacedById: replacement.id));

    expect((await repository.findById(old.id))?.isReplaced, isTrue);
  });

  test('foreign keys are enforced', () async {
    expect(
      () => repository.create(
        draftFor(MeterType.gas).copyWith(propertyId: 'missing'),
      ),
      throwsA(isA<SqliteException>()),
    );
  });
}
