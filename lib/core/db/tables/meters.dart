import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/properties.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A physical meter in a property.
@DataClassName('MeterRow')
@TableIndex(name: 'meters_property_id', columns: {#propertyId})
class Meters extends Table with SyncColumns {
  TextColumn get propertyId => text().references(Properties, #id)();

  /// `cold_water`, `hot_water`, `electricity`, `gas` or `heat`.
  TextColumn get type => text()();

  /// Unit of measure, for example `m3` or `kWh`.
  TextColumn get unit => text()();

  TextColumn get serial => text().nullable()();

  /// Number of whole-number drums on the meter face.
  IntColumn get digits => integer()();

  /// Number of fractional (red) drums on the meter face.
  IntColumn get fractionDigits => integer().withDefault(const Constant(0))();

  DateTimeColumn get installedAt => dateTime()();

  /// Reading at installation as a decimal string.
  TextColumn get initialValue => text()();

  /// Night-zone reading at installation for day/night meters.
  TextColumn get initialValueNight => text().nullable()();

  /// The meter that replaced this one, if any.
  TextColumn get replacedById => text().nullable().references(Meters, #id)();
}
