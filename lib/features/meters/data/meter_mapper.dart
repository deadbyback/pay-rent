import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';

extension MeterRowMapper on MeterRow {
  Meter toDomain({List<MeterSchemeChange> schemes = const []}) => Meter(
    id: id,
    propertyId: propertyId,
    type: MeterType.fromDbName(type),
    unit: unit,
    digits: digits,
    fractionDigits: fractionDigits,
    installedAt: installedAt,
    initialValue: Decimal.parse(initialValue),
    initialValueNight: initialValueNight == null
        ? null
        : Decimal.parse(initialValueNight!),
    serial: serial,
    replacedById: replacedById,
    schemes: schemes,
  );
}

extension MeterSchemeRowMapper on MeterSchemeRow {
  MeterSchemeChange toDomain() => MeterSchemeChange(
    scheme: MeterScheme.fromDbName(scheme),
    validFrom: validFrom,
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
    initialValueNight: Value(initialValueNight?.toString()),
    serial: Value(serial),
    replacedById: Value(replacedById),
  );
}
