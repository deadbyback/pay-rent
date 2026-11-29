import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'meters_providers.g.dart';

/// Meters of the current property, including replaced ones; empty while
/// there is no property.
@riverpod
Stream<List<Meter>> allMeters(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const [];
    return;
  }
  yield* ref.watch(meterRepositoryProvider).watchByProperty(property.id);
}

/// Meters in service: replaced meters are left out.
@riverpod
Future<List<Meter>> currentMeters(Ref ref) async => [
  for (final meter in await ref.watch(allMetersProvider.future))
    if (!meter.isReplaced) meter,
];

/// The meter that [meterId] replaced, if any.
@riverpod
Future<Meter?> replacedMeter(Ref ref, String meterId) async {
  final meters = await ref.watch(allMetersProvider.future);
  return meters.where((m) => m.replacedById == meterId).firstOrNull;
}

/// One meter, or `null` once it is deleted.
@riverpod
Stream<Meter?> meter(Ref ref, String id) =>
    ref.watch(meterRepositoryProvider).watchById(id);
