import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/tariffs/data/catalog_update_store.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_charges.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tariffs_providers.g.dart';

/// Charges of the current property; empty while there is no property.
@riverpod
Stream<List<Charge>> charges(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const [];
    return;
  }
  yield* ref.watch(chargeRepositoryProvider).watchByProperty(property.id);
}

/// Charges of [propertyId], whichever property is current.
@riverpod
Stream<List<Charge>> propertyCharges(Ref ref, String propertyId) =>
    ref.watch(chargeRepositoryProvider).watchByProperty(propertyId);

/// One charge, or `null` once it is deleted.
@riverpod
Stream<Charge?> charge(Ref ref, String id) =>
    ref.watch(chargeRepositoryProvider).watchById(id);

/// Suggested charges for meters and common fees not billed yet.
@riverpod
Future<List<ChargePreset>> suggestedCharges(Ref ref) async => chargePresets(
  meters: await ref.watch(currentMetersProvider.future),
  existing: await ref.watch(chargesProvider.future),
  today: ref.watch(clockProvider).now(),
);

/// Fills charges in from the tariff directory.
@Riverpod(keepAlive: true)
Future<CatalogCharges> catalogCharges(Ref ref) async => CatalogCharges(
  ref.watch(chargeRepositoryProvider),
  await ref.watch(tariffCatalogProvider.future),
);

/// Directory prices newer than what each charge of the current property
/// has, by charge id. Prices the user dismissed are left out.
@riverpod
Future<Map<String, List<CatalogRate>>> catalogUpdates(Ref ref) async {
  final catalog = await ref.watch(tariffCatalogProvider.future);
  final charges = await ref.watch(chargesProvider.future);
  final meters = {
    for (final Meter m in await ref.watch(allMetersProvider.future)) m.id: m,
  };
  final area = (await ref.watch(currentPropertyProvider.future))?.area;
  final gasSuppliers = {
    for (final m in meters.values)
      if (m.type == MeterType.gas && !m.isReplaced) ?m.supplier?.supplierId,
  };
  final store = ref.watch(catalogUpdateStoreProvider);
  return {
    for (final charge in charges)
      if ([
            for (final rate in catalog.updatesFor(
              charge,
              meters[charge.meterId],
              area: area ?? const PropertyArea(),
              supplierIds: gasSuppliers,
            ))
              if (!store.isDismissed(charge.id, rate)) rate,
          ]
          case final rates when rates.isNotEmpty)
        charge.id: rates,
  };
}
