import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';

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
    initialPhotoId: initialPhotoId,
    serial: serial,
    replacedById: replacedById,
    supplier: switch ((submitFromDay, submitToDay)) {
      (final from?, final to?) => MeterSupplier(
        window: SubmissionWindow(fromDay: from, toDay: to),
        supplierId: supplierId,
        name: supplierName,
        account: supplierAccount,
        link: supplierLink,
      ),
      _ => null,
    },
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
    initialPhotoId: Value(initialPhotoId),
    serial: Value(serial),
    replacedById: Value(replacedById),
    supplierId: Value(supplier?.supplierId),
    supplierName: Value(supplier?.name),
    supplierAccount: Value(supplier?.account),
    supplierLink: Value(supplier?.link),
    submitFromDay: Value(supplier?.window.fromDay),
    submitToDay: Value(supplier?.window.toDay),
  );
}
