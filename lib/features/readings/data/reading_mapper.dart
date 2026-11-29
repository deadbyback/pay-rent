import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/readings/domain/photo.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

extension ReadingRowMapper on ReadingRow {
  Reading toDomain() => Reading(
    id: id,
    meterId: meterId,
    takenAt: takenAt,
    value: Decimal.parse(value),
    valueNight: valueNight == null ? null : Decimal.parse(valueNight!),
    source: ReadingSource.fromDbName(source),
    photoId: photoId,
    note: note,
  );
}

extension ReadingCompanionMapper on Reading {
  /// Columns a user edit can change; sync columns are set by the repository.
  ReadingsCompanion toCompanion() => ReadingsCompanion(
    meterId: Value(meterId),
    takenAt: Value(takenAt),
    value: Value(value.toString()),
    valueNight: Value(valueNight?.toString()),
    source: Value(source.dbName),
    photoId: Value(photoId),
    note: Value(note),
  );
}

extension PhotoRowMapper on PhotoRow {
  Photo toDomain() =>
      Photo(id: id, path: path, sha256: sha256, takenAt: takenAt);
}
