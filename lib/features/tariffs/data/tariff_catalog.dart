import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tariff_catalog.g.dart';

/// The directory of household tariffs.
///
/// Bundled with the app for now. The JSON format is also what a server
/// will serve later, so prices can change without a release: the app
/// will keep the copy with the highest [version].
class TariffCatalog {
  const new(this.tariffs, {this.version = 0, this.checkedAt});

  /// Parses the directory's JSON. Entries this app version cannot read
  /// (a new meter type, scope or zone) are skipped, never fatal.
  factory parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final tariffs = <CatalogTariff>[];
    for (final entry in json['tariffs'] as List<dynamic>) {
      final e = entry as Map<String, dynamic>;
      try {
        final scope = TariffScope.fromName(e['scope'] as String);
        final rates = [
          for (final r in e['rates'] as List<dynamic>)
            CatalogRate(
              price: Decimal.parse(
                (r as Map<String, dynamic>)['price'] as String,
              ),
              validFrom: _day(r['validFrom'] as String),
            ),
        ]..sort((a, b) => a.validFrom.compareTo(b.validFrom));
        final tariff = CatalogTariff(
          id: e['id'] as String,
          scope: scope!,
          meterTypes: {
            for (final t in e['meterTypes'] as List<dynamic>)
              MeterType.fromDbName(t as String),
          },
          unit: e['unit'] as String,
          zone: TariffZone.fromDbName(e['zone'] as String? ?? 'any'),
          names: (e['names'] as Map<String, dynamic>).cast<String, String>(),
          rates: rates,
          supplierIds: {
            for (final id in e['supplierIds'] as List<dynamic>? ?? const [])
              id as String,
          },
          sources: [
            for (final s in e['sources'] as List<dynamic>? ?? const [])
              Uri.parse(s as String),
          ],
        );
        final valid =
            rates.isNotEmpty &&
            rates.every((r) => r.price > Decimal.zero) &&
            tariff.names.containsKey('uk') &&
            (scope != TariffScope.supplier || tariff.supplierIds.isNotEmpty);
        if (valid) tariffs.add(tariff);
      } on Object {
        continue;
      }
    }
    return TariffCatalog(
      tariffs,
      version: json['version'] as int? ?? 0,
      checkedAt: switch (json['checkedAt']) {
        final String day => _day(day),
        _ => null,
      },
    );
  }

  static const assetPath = 'assets/tariffs/ua.json';

  static const empty = TariffCatalog([]);

  final List<CatalogTariff> tariffs;
  final int version;

  /// Day the prices were last checked against their sources.
  final DateTime? checkedAt;

  static DateTime _day(String text) {
    final date = DateTime.parse(text);
    return DateTime.utc(date.year, date.month, date.day);
  }

  /// The tariff for [zone] of [meter], or `null` when the price has to be
  /// typed in.
  ///
  /// A tariff of the meter's own supplier wins, then a regulated one. The
  /// most common offer is suggested only while the supplier is unknown or
  /// from the directory: a supplier the user named has its own prices.
  CatalogTariff? forMeter(Meter meter, TariffZone zone) {
    final candidates = [
      for (final t in tariffs)
        if (t.meterTypes.contains(meter.type) &&
            t.unit == meter.unit &&
            t.zone == zone)
          t,
    ];
    final supplier = meter.supplier;
    final supplierId = supplier?.supplierId;
    CatalogTariff? first(TariffScope scope) =>
        candidates.where((t) => t.scope == scope).firstOrNull;
    return candidates
            .where(
              (t) =>
                  t.scope == TariffScope.supplier &&
                  supplierId != null &&
                  t.supplierIds.contains(supplierId),
            )
            .firstOrNull ??
        first(TariffScope.regulated) ??
        (supplier == null || supplierId != null
            ? first(TariffScope.defaultOffer)
            : null);
  }

  /// Directory prices newer than everything [charge] has, for a per-unit
  /// charge billed by [meter]. Empty when the charge is up to date.
  List<CatalogRate> updatesFor(Charge charge, Meter? meter) {
    if (charge.kind != ChargeKind.perUnit || meter == null) return const [];
    final latest = charge.latestRate;
    final tariff = forMeter(meter, charge.zone);
    if (latest == null || tariff == null) return const [];
    final updates = <CatalogRate>[];
    var price = latest.price;
    for (final rate in tariff.ratesAfter(latest.validFrom)) {
      if (rate.price != price) updates.add(rate);
      price = rate.price;
    }
    return updates;
  }
}

/// The tariff directory. Loads the bundled copy.
@Riverpod(keepAlive: true)
Future<TariffCatalog> tariffCatalog(Ref ref) async =>
    TariffCatalog.parse(await rootBundle.loadString(TariffCatalog.assetPath));
