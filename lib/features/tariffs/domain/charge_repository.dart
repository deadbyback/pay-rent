import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

abstract interface class ChargeRepository {
  /// Live charges of a property with their rates, oldest first.
  Stream<List<Charge>> watchByProperty(String propertyId);

  /// Live charges of a property with their rates, read once.
  Future<List<Charge>> findByProperty(String propertyId);

  Stream<Charge?> watchById(String id);

  Future<Charge?> findById(String id);

  /// Creates the charge with its first rate.
  Future<Charge> create(ChargeDraft draft);

  /// Saves the charge's own fields. [Charge.rates] is ignored: change them
  /// with [setRate] and [deleteRate].
  Future<void> update(Charge charge);

  /// From [validFrom] on, the charge costs [price]. A rate on the same day
  /// is replaced.
  Future<void> setRate(
    String chargeId,
    Decimal price, {
    required DateTime validFrom,
  });

  /// Removes the rate starting on [validFrom]. The last remaining rate
  /// cannot be removed.
  Future<void> deleteRate(String chargeId, {required DateTime validFrom});

  /// Moves per-unit charges of [fromMeterId] to [toMeterId], used when a
  /// meter is replaced.
  Future<void> reassignMeter(String fromMeterId, String toMeterId);

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
