import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/meters.dart';
import 'package:pay_rent/core/db/tables/photos.dart';
import 'package:pay_rent/core/db/tables/readings.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A reading the user sent to the meter's supplier (FR-32).
@DataClassName('SubmissionRow')
@TableIndex(name: 'submissions_meter_id', columns: {#meterId})
class Submissions extends Table with SyncColumns {
  TextColumn get meterId => text().references(Meters, #id)();

  TextColumn get readingId => text().references(Readings, #id)();

  /// When the user sent it.
  DateTimeColumn get submittedAt => dateTime()();

  /// How: `telegram`, `viber`, `app`, `webForm`, `cabinet`, `phone` or
  /// `other`.
  TextColumn get channel => text().nullable()();

  /// Request number or the bot's reply, as proof.
  TextColumn get confirmation => text().nullable()();

  /// Screenshot of the reply, as proof.
  TextColumn get photoId => text().nullable().references(Photos, #id)();
}
