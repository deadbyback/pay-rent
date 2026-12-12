/// What the app has built in for a country: its currency and the local
/// directories.
///
/// A property belongs to a pack through its currency, for now: the data
/// model has no country field, and adding one waits for the sync schema.
/// Anything country-specific (the tariff and supplier directories, the
/// list of regions) is shown only for a pack that has it, so a new
/// country is a new pack plus its data, never a change to the core.
enum RegionPack {
  /// Ukraine: hryvnia, the bundled tariff and supplier directories and
  /// the oblast list.
  ua(
    currency: 'UAH',
    hasTariffDirectory: true,
    hasSupplierDirectory: true,
    hasRegions: true,
  ),

  /// Poland: złoty. Tariffs are set by municipalities and sellers, so
  /// prices are typed in; directories can be added later.
  pl(
    currency: 'PLN',
    hasTariffDirectory: false,
    hasSupplierDirectory: false,
    hasRegions: false,
  ),

  /// Euro countries without a pack of their own yet.
  eu(
    currency: 'EUR',
    hasTariffDirectory: false,
    hasSupplierDirectory: false,
    hasRegions: false,
  );

  new({
    required this.currency,
    required this.hasTariffDirectory,
    required this.hasSupplierDirectory,
    required this.hasRegions,
  });

  /// ISO 4217 code of the pack's currency.
  final String currency;

  final bool hasTariffDirectory;
  final bool hasSupplierDirectory;

  /// The property form offers the country's regions.
  final bool hasRegions;

  /// The currencies a property can be created in.
  static List<String> get currencies => [for (final p in values) p.currency];

  /// The pack of [currency]. An unknown code (or none) is Ukraine, where
  /// every property made before packs existed lives.
  static RegionPack forCurrency(String? currency) =>
      values.firstWhere((pack) => pack.currency == currency, orElse: () => ua);
}
