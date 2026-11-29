import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';

extension MeterRowMapper on MeterRow {
  Meter toDomain() => Meter(
    id: id,
    propertyId: propertyId,
    type: MeterType.fromDbName(type),
    unit: unit,
    digits: digits,
    fractionDigits: fractionDigits,
    installedAt: installedAt,
    initialValue: Decimal.parse(initialValue),
    serial: serial,
    replacedById: replacedById,
  );
}

extension MeterCompanionMapper on Meter {
  /// Columns a user edit can change; sync columns are set by the repository.
  MetersCompanion toCompanion() => MetersCompanion(
    propertyId: Value(propertyId),
    type: Value(type.dbName),
    unit: Value(unit),
    digits: Value(digits),
    fractionDigits: Value(fractionDigits),
    installedAt: Value(installedAt),
    initialValue: Value(initialValue.toString()),
    serial: Value(serial),
    replacedById: Value(replacedById),
  );
}
