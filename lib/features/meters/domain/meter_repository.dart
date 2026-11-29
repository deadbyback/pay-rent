import 'package:pay_rent/features/meters/domain/meter.dart';

abstract interface class MeterRepository {
  /// Meters of a property that are not deleted, oldest first.
  Stream<List<Meter>> watchByProperty(String propertyId);

  Future<Meter?> findById(String id);

  Future<Meter> create(MeterDraft draft);

  Future<void> update(Meter meter);

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
