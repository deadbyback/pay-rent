import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';

extension PropertyRowMapper on PropertyRow {
  Property toDomain() => Property(
    id: id,
    name: name,
    role: PropertyRole.values.byName(role),
    address: address,
    region: UaRegion.byCode(regionCode),
    city: city,
    areaM2: areaM2 == null ? null : Decimal.parse(areaM2!),
    residents: residents,
    currency: currency,
  );
}

extension PropertyCompanionMapper on Property {
  /// Columns a user edit can change; sync columns are set by the repository.
  PropertiesCompanion toCompanion() => PropertiesCompanion(
    name: Value(name),
    role: Value(role.name),
    address: Value(address),
    regionCode: Value(region?.code),
    city: Value(city),
    areaM2: Value(areaM2?.toString()),
    residents: Value(residents),
    currency: Value(currency),
  );
}
