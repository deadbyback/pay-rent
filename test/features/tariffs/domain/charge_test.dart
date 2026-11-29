import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/price_input.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

void main() {
  final charge = Charge(
    id: 'c1',
    propertyId: 'p1',
    kind: ChargeKind.perUnit,
    title: 'Electricity',
    meterId: 'm1',
    activeMonths: ActiveMonths.heatingSeason,
    rates: [
      TariffRate(price: Decimal.parse('2.64'), validFrom: DateTime.utc(2024)),
      TariffRate(
        price: Decimal.parse('4.32'),
        validFrom: DateTime.utc(2024, 6),
      ),
    ],
  );

  group('Charge', () {
    test('priceAt picks the rate in effect on the day', () {
      expect(charge.priceAt(DateTime.utc(2023, 12, 31)), isNull);
      expect(charge.priceAt(DateTime.utc(2024)), Decimal.parse('2.64'));
      expect(charge.priceAt(DateTime.utc(2024, 5, 31)), Decimal.parse('2.64'));
      expect(charge.priceAt(DateTime.utc(2024, 6)), Decimal.parse('4.32'));
      expect(charge.priceAt(DateTime.utc(2030)), Decimal.parse('4.32'));
    });

    test('displayRate falls back to the first rate before it starts', () {
      expect(charge.displayRate(DateTime.utc(2020)), charge.rates.first);
      expect(charge.displayRate(DateTime.utc(2025)), charge.rates.last);
      expect(charge.latestRate, charge.rates.last);
    });

    test('isActiveIn follows the active months', () {
      expect(charge.isActiveIn(1), isTrue);
      expect(charge.isActiveIn(7), isFalse);
    });
  });

  group('ChargeKind and TariffZone', () {
    test('round-trip through their database names', () {
      for (final kind in ChargeKind.values) {
        expect(ChargeKind.fromDbName(kind.dbName), kind);
      }
      for (final zone in TariffZone.values) {
        expect(TariffZone.fromDbName(zone.dbName), zone);
      }
      expect(ChargeKind.perPerson.dbName, 'per_person');
    });
  });

  group('parsePriceInput', () {
    test('accepts a comma or a dot and tariffs finer than a kopiyka', () {
      expect(parsePriceInput('4,32'), Decimal.parse('4.32'));
      expect(parsePriceInput('30.384'), Decimal.parse('30.384'));
      expect(parsePriceInput('1 200'), Decimal.parse('1200'));
      expect(parsePriceInput('0'), Decimal.zero);
    });

    test('rejects malformed input and too many decimals', () {
      expect(parsePriceInput(''), isNull);
      expect(parsePriceInput('abc'), isNull);
      expect(parsePriceInput('-1'), isNull);
      expect(parsePriceInput('1.23456'), isNull);
    });
  });
}
