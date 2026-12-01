import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late DriftChargeRepository charges;
  late Property property;
  late Meter meter;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.own));
    meter = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.electricity,
        installedAt: DateTime.utc(2026),
      ),
    );
    charges = DriftChargeRepository(db, ids, clock);
  });

  tearDown(() => db.close());

  ChargeDraft electricity({String price = '4.32'}) => ChargeDraft(
    propertyId: property.id,
    kind: ChargeKind.perUnit,
    title: 'Electricity',
    price: Decimal.parse(price),
    validFrom: DateTime.utc(2026),
    meterId: meter.id,
  );

  List<(Decimal, DateTime)> rates(Charge? charge) => [
    for (final r in charge!.rates) (r.price, r.validFrom),
  ];

  test('round-trips a charge with its first rate', () async {
    final created = await charges.create(
      electricity(price: '30.384').copyWith(
        zone: TariffZone.night,
        activeMonths: ActiveMonths.heatingSeason,
      ),
    );

    expect(await charges.findById(created.id), created);
    final row = await db.select(db.charges).getSingle();
    expect((row.kind, row.zone), ('per_unit', 'night'));
    expect((await db.select(db.tariffRates).getSingle()).price, '30.384');
  });

  test('drops the meter and zone of charges not billed by a meter', () async {
    final created = await charges.create(
      electricity().copyWith(kind: ChargeKind.fixed, zone: TariffZone.day),
    );
    expect((created.meterId, created.zone), (null, TariffZone.any));
  });

  test('keeps the annual capacity of per-capacity charges only', () async {
    final distribution = await charges.create(
      electricity().copyWith(
        kind: ChargeKind.perCapacity,
        title: 'Gas distribution',
        price: Decimal.parse('1.788'),
        annualCapacity: Decimal.parse('1200.5'),
      ),
    );
    final found = await charges.findById(distribution.id);
    expect(found!.annualCapacity, Decimal.parse('1200.5'));
    expect(found.kind, ChargeKind.perCapacity);
    expect(found.meterId, isNull);

    await charges.update(found.copyWith(annualCapacity: Decimal.parse('980')));
    expect(
      (await charges.findById(distribution.id))!.annualCapacity,
      Decimal.parse('980'),
    );

    final fixed = await charges.create(
      electricity().copyWith(
        kind: ChargeKind.fixed,
        annualCapacity: Decimal.one,
      ),
    );
    expect((await charges.findById(fixed.id))!.annualCapacity, isNull);
  });

  test('a per-unit charge needs a meter', () {
    expect(
      () => charges.create(electricity().copyWith(meterId: null)),
      throwsArgumentError,
    );
  });

  test('lists live charges of a property with rates oldest first', () async {
    final a = await charges.create(electricity());
    final b = await charges.create(
      electricity().copyWith(kind: ChargeKind.fixed, title: 'Rent'),
    );
    await charges.setRate(
      a.id,
      Decimal.parse('2.64'),
      validFrom: DateTime.utc(2025),
    );
    await charges.delete(b.id);

    final list = await charges.watchByProperty(property.id).first;
    expect(list.map((c) => c.id), [a.id]);
    expect(rates(list.single), [
      (Decimal.parse('2.64'), DateTime.utc(2025)),
      (Decimal.parse('4.32'), DateTime.utc(2026)),
    ]);
  });

  test('setRate replaces a rate on the same day', () async {
    final c = await charges.create(electricity());
    await charges.setRate(
      c.id,
      Decimal.parse('5'),
      validFrom: DateTime.utc(2026, 6),
    );
    await charges.setRate(
      c.id,
      Decimal.parse('4.5'),
      validFrom: DateTime.utc(2026),
    );

    expect(rates(await charges.findById(c.id)), [
      (Decimal.parse('4.5'), DateTime.utc(2026)),
      (Decimal.parse('5'), DateTime.utc(2026, 6)),
    ]);
  });

  test('deleteRate keeps at least one rate', () async {
    final c = await charges.create(electricity());
    await charges.setRate(
      c.id,
      Decimal.parse('5'),
      validFrom: DateTime.utc(2026, 6),
    );

    await charges.deleteRate(c.id, validFrom: DateTime.utc(2026, 6));
    expect(rates(await charges.findById(c.id)), [
      (Decimal.parse('4.32'), DateTime.utc(2026)),
    ]);
    await expectLater(
      charges.deleteRate(c.id, validFrom: DateTime.utc(2026)),
      throwsStateError,
    );
  });

  test('update saves the fields but not the rates', () async {
    final c = await charges.create(electricity());
    await charges.update(
      c.copyWith(
        title: 'Power',
        zone: TariffZone.day,
        activeMonths: ActiveMonths.of(const [1, 2]),
        rates: const [],
      ),
    );

    final saved = await charges.findById(c.id);
    expect(saved?.title, 'Power');
    expect(saved?.zone, TariffZone.day);
    expect(saved?.activeMonths.months, [1, 2]);
    expect(saved?.rates, c.rates);
  });

  test('reassignMeter moves charges to the new meter', () async {
    final c = await charges.create(electricity());
    final other = await charges.create(
      electricity().copyWith(kind: ChargeKind.fixed, title: 'Rent'),
    );
    final replacement = await DriftMeterRepository(db, ids, FakeClock(testNow))
        .create(
          MeterDraft.defaultsFor(
            propertyId: property.id,
            type: MeterType.electricity,
            installedAt: DateTime.utc(2026, 6),
          ),
        );

    await charges.reassignMeter(meter.id, replacement.id);

    expect((await charges.findById(c.id))?.meterId, replacement.id);
    expect((await charges.findById(other.id))?.meterId, isNull);
  });
}
