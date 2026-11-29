import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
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

  group('zone schemes', () {
    test('a new electricity meter starts with its scheme', () async {
      final created = await repository.create(
        draftFor(MeterType.electricity).copyWith(
          scheme: MeterScheme.dayNight,
          initialValueNight: Decimal.parse('5000'),
        ),
      );

      final found = await repository.findById(created.id);
      expect(found, created);
      expect(found?.schemes, [
        MeterSchemeChange(
          scheme: MeterScheme.dayNight,
          validFrom: DateTime.utc(2024, 3),
        ),
      ]);
      expect(found?.initialValueNight, Decimal.parse('5000'));
    });

    test('a single-tariff meter keeps no night reading', () async {
      final created = await repository.create(
        draftFor(MeterType.electricity)
            .copyWith(initialValueNight: Decimal.parse('5000')),
      );

      expect((await repository.findById(created.id))?.initialValueNight, null);
    });

    test('meters without zones have no scheme history', () async {
      final water = await repository.create(draftFor(MeterType.coldWater));

      expect((await repository.findById(water.id))?.schemes, isEmpty);
    });

    test('only meters with zones accept day/night', () async {
      expect(
        () => repository.create(
          draftFor(MeterType.gas).copyWith(scheme: MeterScheme.dayNight),
        ),
        throwsArgumentError,
      );
      expect(await db.select(db.meters).get(), isEmpty);
    });

    test('setScheme adds a change from the given date', () async {
      final meter = await repository.create(draftFor(MeterType.electricity));

      await repository.setScheme(
        meter.id,
        MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 6),
      );

      final found = await repository.findById(meter.id);
      expect(found?.schemes.map((c) => (c.scheme, c.validFrom)), [
        (MeterScheme.single, DateTime.utc(2024, 3)),
        (MeterScheme.dayNight, DateTime.utc(2026, 6)),
      ]);
    });

    test('setScheme replaces changes on or after the date', () async {
      final meter = await repository.create(draftFor(MeterType.electricity));
      await repository.setScheme(
        meter.id,
        MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 6),
      );

      await repository.setScheme(
        meter.id,
        MeterScheme.single,
        validFrom: DateTime.utc(2026, 2),
      );

      final found = await repository.findById(meter.id);
      expect(found?.schemes.map((c) => c.scheme), [MeterScheme.single]);
      expect(found?.latestScheme, MeterScheme.single);
    });

    test('setScheme before installation rewrites the first scheme', () async {
      final meter = await repository.create(draftFor(MeterType.electricity));

      await repository.setScheme(
        meter.id,
        MeterScheme.dayNight,
        validFrom: DateTime.utc(2020),
      );

      final found = await repository.findById(meter.id);
      expect(found?.schemes, [
        MeterSchemeChange(
          scheme: MeterScheme.dayNight,
          validFrom: DateTime.utc(2024, 3),
        ),
      ]);
    });

    test('watchById emits scheme changes', () async {
      final meter = await repository.create(draftFor(MeterType.electricity));
      final updates = repository
          .watchById(meter.id)
          .map((m) => m?.latestScheme);
      final expectation = expectLater(
        updates,
        emitsInOrder([MeterScheme.single, MeterScheme.dayNight]),
      );

      await repository.setScheme(
        meter.id,
        MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 6),
      );
      await expectation;
    });

    test('watchByProperty keeps meters in creation order', () async {
      final power = await repository.create(draftFor(MeterType.electricity));
      clock.current = clock.current.add(const Duration(seconds: 1));
      final water = await repository.create(draftFor(MeterType.coldWater));
      await repository.setScheme(
        power.id,
        MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 6),
      );

      final meters = await repository.watchByProperty(property.id).first;
      expect(meters.map((m) => m.id), [power.id, water.id]);
      expect(meters.first.schemes, hasLength(2));
    });
  });
}
