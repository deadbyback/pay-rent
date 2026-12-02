import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// Something billed every month: a metered utility, a fee per m², a fixed
/// amount or a fee per resident. Prices live in `TariffRates`.
@DataClassName('ChargeRow')
@TableIndex(name: 'charges_property_id', columns: {#propertyId})
class Charges extends Table with SyncColumns {
  TextColumn get propertyId => text().references(Properties, #id)();

  /// `per_unit`, `per_area`, `fixed`, `per_person` or `per_capacity`.
  TextColumn get kind => text()();

  /// The meter a `per_unit` charge is billed by.
  TextColumn get meterId => text().nullable().references(Meters, #id)();

  /// `any`, `day` or `night`: which zone of a day/night meter is billed.
  TextColumn get zone => text().withDefault(const Constant('any'))();

  TextColumn get title => text().withLength(min: 1, max: 100)();

  /// Decimal string in m³ a year: the contracted capacity a
  /// `per_capacity` charge such as gas distribution is billed by.
  TextColumn get annualCapacity => text().nullable()();

  /// Months the charge applies in: bit 0 is January. 4095 is all year.
  IntColumn get activeMonths => integer().withDefault(const Constant(4095))();
}
