import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/data/meter_mapper.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_meter_repository.g.dart';

class DriftMeterRepository implements MeterRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  SimpleSelectStatement<$MetersTable, MeterRow> get _alive =>
      _db.select(_db.meters)..where((m) => m.deletedAt.isNull());

  @override
  Stream<List<Meter>> watchByProperty(String propertyId) {
    final query = _alive
      ..where((m) => m.propertyId.equals(propertyId))
      ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]);
    return query.watch().map(
      (rows) => [for (final row in rows) row.toDomain()],
    );
  }

  @override
  Future<Meter?> findById(String id) async {
    final query = _alive..where((m) => m.id.equals(id));
    final row = await query.getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Meter> create(MeterDraft draft) async {
    final now = _clock.now();
    final meter = Meter(
      id: _ids.newId(),
      propertyId: draft.propertyId,
      type: draft.type,
      unit: draft.unit,
      digits: draft.digits,
      fractionDigits: draft.fractionDigits,
      installedAt: draft.installedAt,
      initialValue: draft.initialValue,
      serial: draft.serial,
    );
    await _db
        .into(_db.meters)
        .insert(
          meter.toCompanion().copyWith(
            id: Value(meter.id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return meter;
  }

  @override
  Future<void> update(Meter meter) async {
    await (_db.update(_db.meters)
          ..where((m) => m.id.equals(meter.id) & m.deletedAt.isNull()))
        .write(meter.toCompanion().copyWith(updatedAt: Value(_clock.now())));
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.meters)..where((m) => m.id.equals(id))).write(
      MetersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}

@Riverpod(keepAlive: true)
MeterRepository meterRepository(Ref ref) => DriftMeterRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
