import 'package:pay_rent/core/transactions/transaction_runner.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/property_repository.dart';

/// Creates a property together with its meters, as the first-run wizard
/// does. All or nothing: a failure leaves no half-created property.
class SetUpProperty {
  new(this._properties, this._meters, this._transactions);

  final PropertyRepository _properties;
  final MeterRepository _meters;
  final TransactionRunner _transactions;

  /// The `propertyId` of each of [meters] is replaced with the new
  /// property's id, so callers may leave it empty.
  Future<Property> call(PropertyDraft property, List<MeterDraft> meters) =>
      _transactions.run(() async {
        final created = await _properties.create(property);
        for (final meter in meters) {
          await _meters.create(meter.copyWith(propertyId: created.id));
        }
        return created;
      });
}
