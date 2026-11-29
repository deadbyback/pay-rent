import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// Tariff zone scheme of a meter over time. Each row starts a period that
/// lasts until the next row of the same meter.
@DataClassName('MeterSchemeRow')
@TableIndex(name: 'meter_schemes_meter_id', columns: {#meterId})
class MeterSchemes extends Table with SyncColumns {
  TextColumn get meterId => text().references(Meters, #id)();

  /// `single` or `day_night`.
  TextColumn get scheme => text()();

  DateTimeColumn get validFrom => dateTime()();
}
