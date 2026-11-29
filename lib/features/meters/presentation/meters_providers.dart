import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'meters_providers.g.dart';

/// Meters of the current property; empty while there is no property.
@riverpod
Stream<List<Meter>> currentMeters(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const [];
    return;
  }
  yield* ref.watch(meterRepositoryProvider).watchByProperty(property.id);
}

/// One meter, or `null` once it is deleted.
@riverpod
Stream<Meter?> meter(Ref ref, String id) =>
    ref.watch(meterRepositoryProvider).watchById(id);
