import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_charges.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Property property;
  late DriftChargeRepository charges;
  final today = DateTime.utc(2026, 11, 30);

  final catalog = TariffCatalog([
    CatalogTariff(
      id: 'day',
      scope: TariffScope.regulated,
      meterTypes: const {MeterType.electricity},
      unit: 'kWh',
      zone: TariffZone.day,
      names: const {'uk': 'День'},
      rates: [
        CatalogRate(
          price: Decimal.parse('4.32'),
          validFrom: DateTime.utc(2024, 6),
        ),
      ],
    ),
    CatalogTariff(
      id: 'night',
      scope: TariffScope.regulated,
      meterTypes: const {MeterType.electricity},
      unit: 'kWh',
      zone: TariffZone.night,
      names: const {'uk': 'Ніч'},
      rates: [
        CatalogRate(
          price: Decimal.parse('2.16'),
          validFrom: DateTime.utc(2024, 6),
        ),
      ],
    ),
    CatalogTariff(
      id: 'water',
      scope: TariffScope.supplier,
      supplierIds: const {'water.kyiv'},
      meterTypes: const {MeterType.coldWater},
      unit: 'm3',
      names: const {'uk': 'Вода'},
      rates: [
        CatalogRate(
          price: Decimal.parse('63.79'),
          validFrom: DateTime.utc(2026, 9, 21),
        ),
        CatalogRate(price: Decimal.parse('70'), validFrom: DateTime.utc(2027)),
      ],
    ),
  ]);

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    charges = DriftChargeRepository(db, ids, clock);
  });

  tearDown(() => db.close());

  Future<Meter> addMeter(
    MeterType type, {
    MeterScheme scheme = MeterScheme.single,
    MeterSupplier? supplier,
  }) async {
    final repository = DriftMeterRepository(db, ids, clock);
    final meter = await repository.create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: type,
        installedAt: DateTime.utc(2026),
      ).copyWith(scheme: scheme),
    );
    if (supplier == null) return meter;
    final withSupplier = meter.copyWith(supplier: supplier);
    await repository.update(withSupplier);
    return withSupplier;
  }

  String title(TariffZone zone) => 'Charge ${zone.name}';

  test('adds a charge per zone at the directory price', () async {
    final meter = await addMeter(
      MeterType.electricity,
      scheme: MeterScheme.dayNight,
    );
    final created = await CatalogCharges(
      charges,
      catalog,
    ).addFor(meter, title: title, today: today);

    expect(created.map((c) => (c.zone, c.title, c.rates.single.price)), [
      (TariffZone.day, 'Charge day', Decimal.parse('4.32')),
      (TariffZone.night, 'Charge night', Decimal.parse('2.16')),
    ]);
    expect(created.first.rates.single.validFrom, DateTime.utc(2024, 6));
  });

  test('keeps upcoming prices and skips what is billed already', () async {
    final water = await addMeter(
      MeterType.coldWater,
      supplier: const MeterSupplier(
        window: SubmissionWindow(fromDay: 1, toDay: 28),
        supplierId: 'water.kyiv',
      ),
    );
    final catalogCharges = CatalogCharges(charges, catalog);
    final created = await catalogCharges.addFor(
      water,
      title: title,
      today: today,
    );
    expect(created.single.rates.map((r) => r.price), [
      Decimal.parse('63.79'),
      Decimal.parse('70'),
    ]);

    expect(
      await catalogCharges.addFor(water, title: title, today: today),
      isEmpty,
    );
  });

  test('adds nothing without a tariff', () async {
    final water = await addMeter(MeterType.coldWater);
    expect(
      await CatalogCharges(
        charges,
        catalog,
      ).addFor(water, title: title, today: today),
      isEmpty,
    );
    expect(await charges.watchByProperty(property.id).first, isEmpty);
  });
}
