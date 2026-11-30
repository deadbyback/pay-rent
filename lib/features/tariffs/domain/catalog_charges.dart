import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_repository.dart';

/// Charges filled in from the tariff directory, so the user does not type
/// prices the state or the supplier publishes (FR-16).
class CatalogCharges {
  const new(this._charges, this._catalog);

  final ChargeRepository _charges;
  final TariffCatalog _catalog;

  /// Adds per-unit charges for [meter] at directory prices, for each zone
  /// that is not billed yet and has a known tariff. Upcoming prices are
  /// added as later rates. Returns the charges created.
  Future<List<Charge>> addFor(
    Meter meter, {
    required String Function(TariffZone zone) title,
    required DateTime today,
  }) async {
    if (meter.isReplaced) return const [];
    final existing = await _charges.findByProperty(meter.propertyId);
    bool billed(TariffZone zone) => existing.any(
      (c) =>
          c.kind == ChargeKind.perUnit &&
          c.meterId == meter.id &&
          (c.zone == zone ||
              c.zone == TariffZone.any ||
              zone == TariffZone.any),
    );
    final zones = meter.schemeAt(today) == MeterScheme.dayNight
        ? const [TariffZone.day, TariffZone.night]
        : const [TariffZone.any];
    final created = <Charge>[];
    for (final zone in zones) {
      if (billed(zone)) continue;
      final tariff = _catalog.forMeter(meter, zone);
      if (tariff == null) continue;
      final rate = tariff.rateOn(today);
      final charge = await _charges.create(
        ChargeDraft(
          propertyId: meter.propertyId,
          kind: ChargeKind.perUnit,
          title: title(zone),
          price: rate.price,
          validFrom: rate.validFrom,
          meterId: meter.id,
          zone: zone,
        ),
      );
      await apply(charge.id, tariff.ratesAfter(rate.validFrom));
      created.add((await _charges.findById(charge.id)) ?? charge);
    }
    return created;
  }

  /// Adds directory [rates] to a charge.
  Future<void> apply(String chargeId, List<CatalogRate> rates) async {
    for (final rate in rates) {
      await _charges.setRate(chargeId, rate.price, validFrom: rate.validFrom);
    }
  }
}
