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

  test('every directory entry is readable, named and has channels', () {
    final json = File(SupplierCatalog.assetPath).readAsStringSync();
    final count = RegExp('"id":').allMatches(json).length;
    expect(catalog.suppliers, hasLength(count));
    expect(catalog.suppliers.map((s) => s.id).toSet(), hasLength(count));
    for (final s in catalog.suppliers) {
      expect(s.names.keys, containsAll(['uk', 'ru', 'en']), reason: s.id);
      expect(s.channels, isNotEmpty, reason: s.id);
      expect(
        s.channels.map((c) => c.kind),
        isNot(contains(ChannelKind.other)),
        reason: s.id,
      );
    }
  });

  test('Kyiv gets its grids, water and its own gas network', () {
    expect(serving(MeterType.electricity, kyiv), [
      'power.yasno',
      'power.dtek_kem',
    ]);
    expect(serving(MeterType.coldWater, kyiv), ['water.kyiv']);
    expect(serving(MeterType.gas, kyiv), ['gas.kyivgaz']);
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
    expect(serving(MeterType.gas, odesa), ['gas.odesagaz']);
    expect(
      serving(
        MeterType.gas,
        const PropertyArea(region: UaRegion.odesa, city: 'Ізмаїл'),
      ),
      ['gas.grmu'],
    );
    expect(serving(MeterType.gas, lviv), ['gas.grmu']);
  });

  test('every region under Ukrainian control has a grid operator', () {
    const outside = {UaRegion.crimea, UaRegion.sevastopol, UaRegion.luhansk};
    for (final region in UaRegion.values) {
      if (outside.contains(region)) continue;
      expect(
        serving(MeterType.electricity, PropertyArea(region: region)),
        isNotEmpty,
        reason: region.code,
      );
    }
  });

  test('regional gas networks outside Gas Networks of Ukraine', () {
    const poltava = PropertyArea(region: UaRegion.poltava, city: 'Полтава');
    expect(serving(MeterType.gas, poltava), ['gas.poltavagaz']);
    // Kremenchuk has its own network that is not in the directory yet.
    expect(
      serving(
        MeterType.gas,
        const PropertyArea(region: UaRegion.poltava, city: 'Кременчук'),
      ),
      isEmpty,
    );
  });

  test('big cities get their water company', () {
    const cities = {
      'Харків': UaRegion.kharkiv,
      'Одеса': UaRegion.odesa,
      'Львів': UaRegion.lviv,
      'Запоріжжя': UaRegion.zaporizhzhia,
      'Вінниця': UaRegion.vinnytsia,
      'Полтава': UaRegion.poltava,
      'Житомир': UaRegion.zhytomyr,
      'Чернігів': UaRegion.chernihiv,
      'Черкаси': UaRegion.cherkasy,
    };
    for (final MapEntry(key: city, value: region) in cities.entries) {
      final water = serving(
        MeterType.coldWater,
        PropertyArea(region: region, city: city),
      );
      expect(water, hasLength(1), reason: city);
      // Not the region around it.
      expect(
        serving(MeterType.coldWater, PropertyArea(region: region)),
        isEmpty,
        reason: city,
      );
    }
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
