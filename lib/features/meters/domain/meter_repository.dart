import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';

abstract interface class MeterRepository {
  /// Meters of a property that are not deleted, oldest first, with their
  /// scheme history.
  Stream<List<Meter>> watchByProperty(String propertyId);

  Stream<Meter?> watchById(String id);

  Future<Meter?> findById(String id);

  /// Creates the meter. A meter with zones also gets its first scheme,
  /// valid from the installation date.
  Future<Meter> create(MeterDraft draft);

  /// Saves the meter's own fields. [Meter.schemes] is ignored: change it
  /// with [setScheme].
  Future<void> update(Meter meter);

  /// From [validFrom] on, the meter uses [scheme]. Later changes are
  /// dropped, so this always describes the meter from that date forward.
  /// Dates before installation count as the installation date.
  Future<void> setScheme(
    String meterId,
    MeterScheme scheme, {
    required DateTime validFrom,
  });

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
