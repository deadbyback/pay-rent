import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

/// Who a tariff from the directory applies to.
enum TariffScope {
  /// One price set by the state for every household, like electricity.
  regulated,

  /// The offer most households have, suggested when the supplier is
  /// unknown, like Naftogaz's gas price.
  defaultOffer,

  /// Only the suppliers the tariff lists, like a city's water company.
  supplier;

  static TariffScope? fromName(String value) => switch (value) {
    'regulated' => regulated,
    'default' => defaultOffer,
    'supplier' => supplier,
    _ => null,
  };
}

/// A published price from [validFrom] on.
class CatalogRate {
  const new({required this.price, required this.validFrom});

  final Decimal price;

  /// Calendar day the price starts (UTC midnight).
  final DateTime validFrom;
}

/// A household tariff from the bundled directory
/// (assets/tariffs/ua.json), prefilled into charges (FR-16).
class CatalogTariff {
  const new({
    required this.id,
    required this.scope,
    required this.meterTypes,
    required this.unit,
    required this.names,
    required this.rates,
    this.supplierIds = const {},
    this.zone = TariffZone.any,
    this.sources = const [],
  });

  final String id;
  final TariffScope scope;
  final Set<MeterType> meterTypes;

  /// Unit the price is per, as on meters: `kWh`, `m3`.
  final String unit;

  /// Where the price comes from, by language code; `uk` is always there.
  final Map<String, String> names;

  /// Oldest first, never empty.
  final List<CatalogRate> rates;

  /// Supplier ids from the supplier directory, for [TariffScope.supplier].
  final Set<String> supplierIds;

  final TariffZone zone;

  /// Pages the price was checked on.
  final List<Uri> sources;

  String nameIn(String languageCode) =>
      names[languageCode] ?? names['en'] ?? names['uk']!;

  /// The rate in effect on [day], or the first one while none has started.
  CatalogRate rateOn(DateTime day) {
    var result = rates.first;
    for (final rate in rates) {
      if (rate.validFrom.isAfter(day)) break;
      result = rate;
    }
    return result;
  }

  /// Rates that start after [day], oldest first.
  List<CatalogRate> ratesAfter(DateTime day) => [
    for (final rate in rates)
      if (rate.validFrom.isAfter(day)) rate,
  ];
}
