import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/properties/domain/region_pack.dart';

void main() {
  test('every currency has one pack', () {
    expect(RegionPack.currencies, ['UAH', 'PLN', 'EUR']);
    for (final pack in RegionPack.values) {
      expect(RegionPack.forCurrency(pack.currency), pack);
    }
  });

  test('a place from before packs existed, or an unknown currency, is '
      'Ukrainian', () {
    expect(RegionPack.forCurrency(null), RegionPack.ua);
    expect(RegionPack.forCurrency('USD'), RegionPack.ua);
  });

  test('only Ukraine has directories and regions', () {
    expect(RegionPack.ua.hasTariffDirectory, isTrue);
    expect(RegionPack.ua.hasSupplierDirectory, isTrue);
    expect(RegionPack.ua.hasRegions, isTrue);
    for (final pack in [RegionPack.pl, RegionPack.eu]) {
      expect(pack.hasTariffDirectory, isFalse, reason: pack.name);
      expect(pack.hasSupplierDirectory, isFalse, reason: pack.name);
      expect(pack.hasRegions, isFalse, reason: pack.name);
    }
  });
}
