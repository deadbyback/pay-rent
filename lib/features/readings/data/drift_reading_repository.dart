import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/readings/data/reading_mapper.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_reading_repository.g.dart';

class DriftReadingRepository implements ReadingRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  SimpleSelectStatement<$ReadingsTable, ReadingRow> _byMeter(String meterId) =>
      _db.select(_db.readings)
        ..where((r) => r.meterId.equals(meterId) & r.deletedAt.isNull())
        ..orderBy([(r) => OrderingTerm.asc(r.takenAt)]);

  @override
  Stream<List<Reading>> watchByMeter(String meterId) =>
      _byMeter(meterId)
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<List<Reading>> listByMeter(String meterId) async => [
    for (final row in await _byMeter(meterId).get()) row.toDomain(),
  ];

  @override
  Stream<List<Reading>> watchByProperty(String propertyId) {
    final readings = _db.readings;
    final meters = _db.meters;
    final query =
        _db.select(readings).join([
            innerJoin(meters, meters.id.equalsExp(readings.meterId)),
          ])
          ..where(
            meters.propertyId.equals(propertyId) &
                meters.deletedAt.isNull() &
                readings.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.asc(readings.takenAt)]);
    return query.watch().map(
      (rows) => [for (final row in rows) row.readTable(readings).toDomain()],
    );
  }

  @override
  Future<Reading?> findById(String id) async {
    final row = await (_db.select(
      _db.readings,
    )..where((r) => r.id.equals(id) & r.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Reading> create(ReadingDraft draft) async {
    final now = _clock.now();
    final reading = Reading(
      id: _ids.newId(),
      meterId: draft.meterId,
      takenAt: draft.takenAt,
      value: draft.value,
      valueNight: draft.valueNight,
      source: draft.source,
      photoId: draft.photoId,
      note: draft.note,
    );
    await _db
        .into(_db.readings)
        .insert(
          reading.toCompanion().copyWith(
            id: Value(reading.id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return reading;
  }

  @override
  Future<void> update(Reading reading) async {
    await (_db.update(_db.readings)
          ..where((r) => r.id.equals(reading.id) & r.deletedAt.isNull()))
        .write(reading.toCompanion().copyWith(updatedAt: Value(_clock.now())));
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.readings)..where((r) => r.id.equals(id))).write(
      ReadingsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}

@Riverpod(keepAlive: true)
ReadingRepository readingRepository(Ref ref) => DriftReadingRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
