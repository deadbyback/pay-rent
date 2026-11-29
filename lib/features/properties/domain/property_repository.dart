import 'package:pay_rent/features/properties/domain/property.dart';

abstract interface class PropertyRepository {
  /// All properties that are not deleted, oldest first.
  Stream<List<Property>> watchAll();

  Future<Property?> findById(String id);

  Future<Property> create(PropertyDraft draft);

  Future<void> update(Property property);

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
