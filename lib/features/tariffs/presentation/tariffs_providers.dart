import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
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
