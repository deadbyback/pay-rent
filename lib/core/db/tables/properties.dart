import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A place the user pays for: an apartment or a house.
@DataClassName('PropertyRow')
class Properties extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 100)();

  TextColumn get address => text().nullable()();

  /// ISO 3166-2:UA code, like `UA-30`.
  TextColumn get regionCode => text().named('region_code').nullable()();

  /// Settlement name in Ukrainian, as the geocoder gave it.
  TextColumn get city => text().nullable()();

  /// Area in square meters as a decimal string, for example `54.3`.
  TextColumn get areaM2 => text().named('area_m2').nullable()();

  IntColumn get residents => integer().withDefault(const Constant(1))();

  /// `own`, `tenant` or `landlord`.
  TextColumn get role => text()();

  /// ISO 4217 code.
  TextColumn get currency => text().withDefault(const Constant('UAH'))();
}
