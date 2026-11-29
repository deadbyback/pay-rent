import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/photos.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A value read from a meter on a day.
@DataClassName('ReadingRow')
@TableIndex(name: 'readings_meter_id', columns: {#meterId})
class Readings extends Table with SyncColumns {
  TextColumn get meterId => text().references(Meters, #id)();

  /// Calendar day of the reading (UTC midnight).
  DateTimeColumn get takenAt => dateTime()();

  /// Decimal string; the day zone for day/night meters.
  TextColumn get value => text()();

  /// Night zone of a day/night meter.
  TextColumn get valueNight => text().nullable()();

  /// `manual`, `ocr` or `ocr_edited`.
  TextColumn get source => text()();

  TextColumn get photoId => text().nullable().references(Photos, #id)();

  TextColumn get note => text().nullable()();
}
