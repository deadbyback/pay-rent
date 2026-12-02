import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

void main() {
  final bundled = TariffCatalog.parse(
    File(TariffCatalog.assetPath).readAsStringSync(),
  );
  const window = SubmissionWindow(fromDay: 1, toDay: 28);

  Meter meter(MeterType type, {MeterSupplier? supplier, String? unit}) => Meter(
    id: 'm',
    propertyId: 'p',
    type: type,
    unit: unit ?? type.unit,
    digits: type.digits,
    fractionDigits: type.fractionDigits,
    installedAt: DateTime.utc(2026),
    initialValue: Decimal.zero,
    supplier: supplier,
    schemes: [
      MeterSchemeChange(
        scheme: MeterScheme.single,
        validFrom: DateTime.utc(2026),
      ),
    ],
  );

  MeterSupplier known(String id) =>
      MeterSupplier(window: window, supplierId: id);
  const custom = MeterSupplier(window: window, name: 'My water company');

  group('bundled directory', () {
    test('every entry is readable and has a source', () {
      final json = File(TariffCatalog.assetPath).readAsStringSync();
      final count = RegExp('"id":').allMatches(json).length;
      expect(bundled.tariffs, hasLength(count));
      expect(bundled.version, 3);
      expect(bundled.checkedAt, DateTime.utc(2026, 12));
      for (final t in bundled.tariffs) {
        expect(t.sources, isNotEmpty, reason: t.id);
        expect(t.names.keys, containsAll(['uk', 'ru', 'en']), reason: t.id);
      }
    });

    test('every water company with a price takes cold water readings', () {
      final suppliers = SupplierCatalog.parse(
        File(SupplierCatalog.assetPath).readAsStringSync(),
      );
      for (final t in bundled.tariffs) {
        for (final id in t.supplierIds) {
          final supplier = suppliers.byId(id);
          expect(supplier, isNotNull, reason: t.id);
          expect(supplier!.meterTypes, containsAll(t.meterTypes), reason: t.id);
        }
      }
    });

    test('supplier tariffs name suppliers from the supplier directory', () {
      final suppliers = File('assets/suppliers/ua.json').readAsStringSync();
      for (final t in bundled.tariffs) {
        for (final id in t.supplierIds) {
          expect(suppliers, contains('"id": "$id"'), reason: t.id);
        }
      }
    });
  });

  group('forMeter', () {
    test('electricity has one household price, by zone', () {
      final power = meter(MeterType.electricity);
      expect(
        bundled
            .forMeter(power, TariffZone.any)!
            .rateOn(DateTime.utc(2026, 11))
            .price,
        Decimal.parse('4.32'),
      );
      expect(
        bundled.forMeter(power, TariffZone.night)!.rates.single.price,
        Decimal.parse('2.16'),
      );
      // Regulated prices apply whoever the supplier is.
      expect(
        bundled
            .forMeter(
              meter(MeterType.electricity, supplier: known('power.yasno')),
              TariffZone.day,
            )!
            .rates
            .single
            .price,
        Decimal.parse('4.32'),
      );
    });

    test('water needs a supplier from the directory', () {
      expect(
        bundled.forMeter(meter(MeterType.coldWater), TariffZone.any),
        isNull,
      );
      final kyiv = bundled.forMeter(
        meter(MeterType.coldWater, supplier: known('water.kyiv')),
        TariffZone.any,
      )!;
      expect(kyiv.rates.single.price, Decimal.parse('63.79'));
      expect(kyiv.rates.single.validFrom, DateTime.utc(2026, 9, 21));
      expect(kyiv.nameIn('ru'), startsWith('Киевводоканал'));
      // A vodokanal does not sell hot water.
      expect(
        bundled.forMeter(
          meter(MeterType.hotWater, supplier: known('water.kyiv')),
          TariffZone.any,
        ),
        isNull,
      );
    });

    test('city water companies have their own price', () {
      CatalogRate rate(String supplier) => bundled
          .forMeter(
            meter(MeterType.coldWater, supplier: known(supplier)),
            TariffZone.any,
          )!
          .rateOn(DateTime.utc(2026, 12));
      expect(rate('water.kharkiv').price, Decimal.parse('69.239'));
      expect(rate('water.kharkiv').validFrom, DateTime.utc(2026, 10));
      expect(rate('water.odesa').price, Decimal.parse('65.544'));
      expect(rate('water.lviv').price, Decimal.parse('56.376'));
    });

    test(
      'the common gas offer is not suggested for a supplier the user named',
      () {
        expect(
          bundled.forMeter(meter(MeterType.gas), TariffZone.any)!.id,
          'gas.naftogaz.fixed',
        );
        expect(
          bundled.forMeter(
            meter(MeterType.gas, supplier: known('gas.grmu')),
            TariffZone.any,
          ),
          isNotNull,
        );
        expect(
          bundled.forMeter(
            meter(MeterType.gas, supplier: custom),
            TariffZone.any,
          ),
          isNull,
        );
      },
    );

    test('a meter in other units gets no price', () {
      expect(
        bundled.forMeter(
          meter(MeterType.electricity, unit: 'MWh'),
          TariffZone.any,
        ),
        isNull,
      );
    });
  });

  group('forCapacity', () {
    CatalogTariff? at(
      UaRegion? region, {
      String? city,
      Set<String> suppliers = const {},
    }) => bundled.forCapacity(
      PropertyArea(region: region, city: city),
      supplierIds: suppliers,
    );

    test('every region with an operator branch has a price', () {
      expect(at(UaRegion.kyivCity)!.id, 'gas_distribution.kyivgaz');
      expect(
        at(UaRegion.kyivCity)!.rateOn(DateTime.utc(2026, 12)).price,
        Decimal.parse('0.384'),
      );
      expect(at(UaRegion.lviv)!.id, 'gas_distribution.lviv');
      expect(
        at(UaRegion.odesa, city: 'м. Одеса')!.id,
        'gas_distribution.odesagaz',
      );
    });

    test('a city with its own operator beats the region', () {
      expect(
        at(UaRegion.dnipropetrovsk, city: 'Дніпро')!.id,
        'gas_distribution.dnipro_city',
      );
      expect(
        at(UaRegion.dnipropetrovsk, city: 'Кривий Ріг')!.id,
        'gas_distribution.kryvyi_rih',
      );
      expect(
        at(UaRegion.dnipropetrovsk, city: 'Павлоград')!.id,
        'gas_distribution.dnipropetrovsk',
      );
      expect(
        at(
          UaRegion.kharkiv,
          city: 'Харків',
        )!.rateOn(DateTime.utc(2026, 12)).price,
        Decimal.parse('0.516'),
      );
      expect(
        at(UaRegion.poltava, city: 'Кременчук')!.id,
        'gas_distribution.kremenchukgaz',
      );
    });

    test('every place matches at most one operator', () {
      for (final region in UaRegion.values) {
        final matches = [
          for (final t in bundled.tariffs)
            if (t.kind == ChargeKind.perCapacity &&
                t.coverage!.serves(PropertyArea(region: region)))
              t.id,
        ];
        expect(matches.length, lessThanOrEqualTo(1), reason: '$region');
      }
    });

    test('without a place, only an operator with one price is found', () {
      expect(
        at(null, suppliers: {'gas.kyivgaz'})!.id,
        'gas_distribution.kyivgaz',
      );
      expect(at(null, suppliers: {'gas.grmu'}), isNull);
      expect(at(null), isNull);
    });

    test('a later price is kept as an upcoming rate', () {
      final chernihiv = at(UaRegion.chernihiv)!;
      expect(
        chernihiv.rateOn(DateTime.utc(2026, 6)).price,
        Decimal.parse('2.112'),
      );
      expect(
        chernihiv.rateOn(DateTime.utc(2026, 12)).price,
        Decimal.parse('2.052'),
      );
    });

    test('meter prices never come from distribution tariffs', () {
      final gas = meter(MeterType.gas, supplier: known('gas.kyivgaz'));
      expect(
        bundled.forMeter(gas, TariffZone.any)?.kind,
        anyOf(isNull, ChargeKind.perUnit),
      );
    });

    test('updatesFor offers newer distribution prices', () {
      final charge = Charge(
        id: 'c',
        propertyId: 'p',
        kind: ChargeKind.perCapacity,
        title: 'Distribution',
        rates: [
          TariffRate(
            price: Decimal.parse('2.112'),
            validFrom: DateTime.utc(2026),
          ),
        ],
      );
      final updates = bundled.updatesFor(
        charge,
        null,
        area: const PropertyArea(region: UaRegion.chernihiv),
      );
      expect(updates.single.price, Decimal.parse('2.052'));
      expect(bundled.updatesFor(charge, null), isEmpty);
    });
  });

  test('skips entries it cannot read', () {
    final catalog = TariffCatalog.parse('''
{"version": 2, "tariffs": [
  {"id": "a", "scope": "regulated", "meterTypes": ["electricity"], "unit": "kWh",
   "names": {"uk": "A"}, "rates": [{"price": "4.32", "validFrom": "2024-06-01"}]},
  {"id": "b", "scope": "someday", "meterTypes": ["electricity"], "unit": "kWh",
   "names": {"uk": "B"}, "rates": [{"price": "1", "validFrom": "2024-06-01"}]},
  {"id": "c", "scope": "regulated", "meterTypes": ["steam"], "unit": "kWh",
   "names": {"uk": "C"}, "rates": [{"price": "1", "validFrom": "2024-06-01"}]},
  {"id": "d", "scope": "supplier", "meterTypes": ["gas"], "unit": "m3",
   "names": {"uk": "D"}, "rates": [{"price": "1", "validFrom": "2024-06-01"}]},
  {"id": "e", "scope": "regulated", "meterTypes": ["gas"], "unit": "m3",
   "names": {"uk": "E"}, "rates": []}
]}''');
    expect(catalog.tariffs.map((t) => t.id), ['a']);
    expect(catalog.version, 2);
    expect(catalog.tariffs.single.zone, TariffZone.any);
  });

  group('updatesFor', () {
    final catalog = TariffCatalog([
      CatalogTariff(
        id: 'w',
        scope: TariffScope.supplier,
        supplierIds: const {'water.kyiv'},
        meterTypes: const {MeterType.coldWater},
        unit: 'm3',
        names: const {'uk': 'W'},
        rates: [
          CatalogRate(
            price: Decimal.parse('30.384'),
            validFrom: DateTime.utc(2022),
          ),
          CatalogRate(
            price: Decimal.parse('63.79'),
            validFrom: DateTime.utc(2026, 9, 21),
          ),
          CatalogRate(
            price: Decimal.parse('70'),
            validFrom: DateTime.utc(2027),
          ),
        ],
      ),
    ]);
    final water = meter(MeterType.coldWater, supplier: known('water.kyiv'));
    Charge charge(List<TariffRate> rates) => Charge(
      id: 'c',
      propertyId: 'p',
      kind: ChargeKind.perUnit,
      title: 'Water',
      meterId: 'm',
      rates: rates,
    );

    test('offers prices newer than the latest one', () {
      final old = charge([
        TariffRate(
          price: Decimal.parse('30.384'),
          validFrom: DateTime.utc(2026),
        ),
      ]);
      expect(catalog.updatesFor(old, water).map((r) => r.price), [
        Decimal.parse('63.79'),
        Decimal.parse('70'),
      ]);
    });

    test('a later price of the user wins', () {
      final own = charge([
        TariffRate(
          price: Decimal.parse('50'),
          validFrom: DateTime.utc(2026, 10),
        ),
      ]);
      expect(catalog.updatesFor(own, water).map((r) => r.price), [
        Decimal.parse('70'),
      ]);
      final current = charge([
        TariffRate(price: Decimal.parse('70'), validFrom: DateTime.utc(2027)),
      ]);
      expect(catalog.updatesFor(current, water), isEmpty);
    });

    test('a newer rate at the same price is not an update', () {
      final same = charge([
        TariffRate(
          price: Decimal.parse('63.79'),
          validFrom: DateTime.utc(2026, 9),
        ),
      ]);
      expect(catalog.updatesFor(same, water).map((r) => r.price), [
        Decimal.parse('70'),
      ]);
    });

    test('nothing for a meter without a known tariff', () {
      final old = charge([
        TariffRate(price: Decimal.parse('30'), validFrom: DateTime.utc(2026)),
      ]);
      expect(catalog.updatesFor(old, meter(MeterType.coldWater)), isEmpty);
      expect(catalog.updatesFor(old, null), isEmpty);
    });
  });
}
