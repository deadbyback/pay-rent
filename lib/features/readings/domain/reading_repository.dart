import 'package:pay_rent/features/readings/domain/reading.dart';

abstract interface class ReadingRepository {
  /// Live readings of a meter, oldest first.
  Stream<List<Reading>> watchByMeter(String meterId);

  Future<List<Reading>> listByMeter(String meterId);

  /// Live readings of all live meters of a property, oldest first.
  Stream<List<Reading>> watchByProperty(String propertyId);

  Future<Reading?> findById(String id);

  Future<Reading> create(ReadingDraft draft);

  Future<void> update(Reading reading);

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
