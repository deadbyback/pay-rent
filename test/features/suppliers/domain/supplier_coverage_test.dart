import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';

void main() {
  final catalog = SupplierCatalog.parse(
    File(SupplierCatalog.assetPath).readAsStringSync(),
  );

  List<String> serving(MeterType type, PropertyArea area) => [
    for (final s in catalog.forType(type, area: area))
      if (s.serves(area)) s.id,
  ];

  const kyiv = PropertyArea(region: UaRegion.kyivCity, city: 'Київ');
  const kyivOblast = PropertyArea(region: UaRegion.kyiv, city: 'Бровари');
  const dnipro = PropertyArea(region: UaRegion.dnipropetrovsk, city: 'Дніпро');
  const odesa = PropertyArea(region: UaRegion.odesa, city: 'Одеса');
  const lviv = PropertyArea(region: UaRegion.lviv, city: 'Львів');

  test('every directory entry says where it operates', () {
    for (final s in catalog.suppliers) {
      expect(s.coverage, isNotNull, reason: s.id);
    }
  });

  test('Kyiv gets its grids, water and no gas network', () {
    expect(serving(MeterType.electricity, kyiv), [
      'power.yasno',
      'power.dtek_kem',
    ]);
    expect(serving(MeterType.coldWater, kyiv), ['water.kyiv']);
    expect(serving(MeterType.gas, kyiv), isEmpty);
  });

  test('the region around Kyiv is not the city', () {
    expect(serving(MeterType.electricity, kyivOblast), ['power.dtek_krem']);
    expect(serving(MeterType.coldWater, kyivOblast), isEmpty);
    expect(serving(MeterType.gas, kyivOblast), ['gas.grmu']);
  });

  test('suppliers serving the place come first', () {
    final electricity = catalog.forType(MeterType.electricity, area: dnipro);
    expect(electricity.take(2).map((s) => s.id), [
      'power.yasno',
      'power.dtek_dnem',
    ]);
    expect(
      electricity,
      hasLength(catalog.forType(MeterType.electricity).length),
    );
    expect(serving(MeterType.hotWater, dnipro), ['water.dnipro']);
  });

  test('a city excluded from a region-wide supplier is excluded', () {
    expect(serving(MeterType.gas, odesa), isEmpty);
    expect(
      serving(
        MeterType.gas,
        const PropertyArea(region: UaRegion.odesa, city: 'Ізмаїл'),
      ),
      ['gas.grmu'],
    );
    expect(serving(MeterType.gas, lviv), ['gas.grmu']);
  });

  test('without a region the order is the directory order', () {
    expect(
      catalog.forType(MeterType.electricity, area: const PropertyArea()),
      catalog.forType(MeterType.electricity),
    );
  });

  test('city names match with or without a prefix', () {
    const coverage = SupplierCoverage(cities: {'дніпро'});
    expect(coverage.serves(const PropertyArea(city: 'м. Дніпро')), isTrue);
    expect(coverage.serves(const PropertyArea(city: 'місто Дніпро')), isTrue);
    expect(coverage.serves(const PropertyArea(city: 'Дніпрорудне')), isFalse);
  });
}
