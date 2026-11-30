import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/properties/data/address_locator.dart';
import 'package:pay_rent/features/properties/domain/found_address.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';

void main() {
  group('a region named by a geocoder', () {
    test('is recognised in Ukrainian, Russian and English', () {
      expect(UaRegion.fromName('Київська область'), UaRegion.kyiv);
      expect(UaRegion.fromName('місто Київ'), UaRegion.kyivCity);
      expect(UaRegion.fromName('Київ'), UaRegion.kyivCity);
      expect(UaRegion.fromName('Киевская область'), UaRegion.kyiv);
      expect(UaRegion.fromName('Kyiv Oblast'), UaRegion.kyiv);
      expect(UaRegion.fromName('Kyiv City'), UaRegion.kyivCity);
      expect(
        UaRegion.fromName('Дніпропетровська область'),
        UaRegion.dnipropetrovsk,
      );
      expect(UaRegion.fromName('Odessa Oblast'), UaRegion.odesa);
      expect(
        UaRegion.fromName('Івано-Франківська обл.'),
        UaRegion.ivanoFrankivsk,
      );
      expect(UaRegion.fromName("Зап'орізька"), UaRegion.zaporizhzhia);
      expect(UaRegion.fromName('Чернівецька область'), UaRegion.chernivtsi);
      expect(UaRegion.fromName('Чернігівська область'), UaRegion.chernihiv);
    });

    test('is null when unknown', () {
      expect(UaRegion.fromName(null), isNull);
      expect(UaRegion.fromName('Mazowieckie'), isNull);
    });

    test('codes are unique and every region has three names', () {
      expect(
        UaRegion.values.map((r) => r.code).toSet(),
        hasLength(UaRegion.values.length),
      );
      for (final r in UaRegion.values) {
        expect(UaRegion.byCode(r.code), r);
        expect(UaRegion.fromName(r.nameUk), r, reason: r.nameUk);
        expect(UaRegion.fromName(r.nameRu), r, reason: r.nameRu);
        expect(UaRegion.fromName(r.nameEn), r, reason: r.nameEn);
      }
    });
  });

  test('Ukrainian names sort by the Ukrainian alphabet', () {
    final names = ['Івано-Франківська', 'Житомирська', 'Вінницька', 'Київ']
      ..sort(compareCyrillic);
    expect(names, ['Вінницька', 'Житомирська', 'Івано-Франківська', 'Київ']);
  });

  group('a geocoder answer', () {
    test('becomes an address line without the apartment', () {
      final found = foundAddressFrom(
        country: 'UA',
        adminArea: 'місто Київ',
        locality: 'Київ',
        thoroughfare: 'вулиця Хрещатик',
        subThoroughfare: '22',
      );
      expect(found.line, 'вулиця Хрещатик, 22, Київ');
      expect(found.region, UaRegion.kyivCity);
      expect(found.area.city, 'Київ');
    });

    test('Kyiv without an administrative area is still Kyiv', () {
      final found = foundAddressFrom(
        country: 'UA',
        adminArea: null,
        locality: 'Київ',
        thoroughfare: null,
        subThoroughfare: null,
      );
      expect(found.region, UaRegion.kyivCity);
      expect(found.line, 'Київ');
    });

    test('a house number without a street is dropped', () {
      final found = foundAddressFrom(
        country: 'UA',
        adminArea: 'Львівська область',
        locality: 'Винники',
        thoroughfare: ' ',
        subThoroughfare: '5',
      );
      expect(found.line, 'Винники');
      expect(found.region, UaRegion.lviv);
    });

    test('outside Ukraine there is no region', () {
      final found = foundAddressFrom(
        country: 'PL',
        adminArea: 'Lublin Voivodeship',
        locality: 'Lublin',
        thoroughfare: 'Lwowska',
        subThoroughfare: '1',
      );
      expect(found.region, isNull);
      expect(found.line, 'Lwowska, 1, Lublin');
    });

    test('with nothing found it is empty', () {
      const found = FoundAddress();
      expect(found.isEmpty, isTrue);
      expect(found.line, '');
    });
  });
}
