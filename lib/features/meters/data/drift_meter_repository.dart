import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/data/meter_mapper.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_meter_repository.g.dart';

class DriftMeterRepository implements MeterRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  /// Live meters matching [filter], each joined with its live schemes.
  JoinedSelectStatement<HasResultSet, dynamic> _select(
    Expression<bool> filter,
  ) {
    final meters = _db.meters;
    final schemes = _db.meterSchemes;
    return _db.select(meters).join([
        leftOuterJoin(
          schemes,
          schemes.meterId.equalsExp(meters.id) & schemes.deletedAt.isNull(),
        ),
      ])
      ..where(meters.deletedAt.isNull() & filter)
      ..orderBy([
        OrderingTerm.asc(meters.createdAt),
        OrderingTerm.asc(meters.id),
        OrderingTerm.asc(schemes.validFrom),
      ]);
  }

  /// Folds joined rows into meters, keeping the query order.
  List<Meter> _group(List<TypedResult> rows) {
    final meters = <String, MeterRow>{};
    final schemes = <String, List<MeterSchemeChange>>{};
    for (final row in rows) {
      final meter = row.readTable(_db.meters);
      meters.putIfAbsent(meter.id, () => meter);
      final list = schemes.putIfAbsent(meter.id, () => []);
      if (row.readTableOrNull(_db.meterSchemes) case final scheme?) {
        list.add(scheme.toDomain());
      }
    }
    return [
      for (final meter in meters.values)
        meter.toDomain(schemes: schemes[meter.id]!),
    ];
  }

  @override
  Stream<List<Meter>> watchByProperty(String propertyId) =>
      _select(_db.meters.propertyId.equals(propertyId)).watch().map(_group);

  @override
  Stream<Meter?> watchById(String id) =>
      _select(_db.meters.id.equals(id))
          .watch()
          .map((rows) => _group(rows).firstOrNull);

  @override
  Future<Meter?> findById(String id) async =>
      _group(await _select(_db.meters.id.equals(id)).get()).firstOrNull;

  @override
  Future<Meter> create(MeterDraft draft) {
    if (draft.scheme != MeterScheme.single && !draft.type.supportsZones) {
      throw ArgumentError.value(
        draft.scheme,
        'scheme',
        '${draft.type.name} meters have no zones',
      );
    }
    final hasNight = draft.scheme == MeterScheme.dayNight;
    final schemes = [
      if (draft.type.supportsZones)
        MeterSchemeChange(scheme: draft.scheme, validFrom: draft.installedAt),
    ];
    final meter = Meter(
      id: _ids.newId(),
      propertyId: draft.propertyId,
      type: draft.type,
      unit: draft.unit,
      digits: draft.digits,
      fractionDigits: draft.fractionDigits,
      installedAt: draft.installedAt,
      initialValue: draft.initialValue,
      initialValueNight: hasNight ? draft.initialValueNight : null,
      initialPhotoId: draft.initialPhotoId,
      serial: draft.serial,
      schemes: schemes,
    );
    return _db.transaction(() async {
      final now = _clock.now();
      await _db
          .into(_db.meters)
          .insert(
            meter.toCompanion().copyWith(
              id: Value(meter.id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      for (final change in schemes) {
        await _insertScheme(meter.id, change, now);
      }
      return meter;
    });
  }

  @override
  Future<void> update(Meter meter) async {
    await (_db.update(_db.meters)
          ..where((m) => m.id.equals(meter.id) & m.deletedAt.isNull()))
        .write(meter.toCompanion().copyWith(updatedAt: Value(_clock.now())));
  }

  @override
  Future<void> setScheme(
    String meterId,
    MeterScheme scheme, {
    required DateTime validFrom,
  }) => _db.transaction(() async {
    final meter = await findById(meterId);
    if (meter == null) throw StateError('Meter $meterId not found');
    if (!meter.type.supportsZones && scheme != MeterScheme.single) {
      throw ArgumentError.value(scheme, 'scheme', 'meter has no zones');
    }
    final from = validFrom.isBefore(meter.installedAt)
        ? meter.installedAt
        : validFrom;
    final now = _clock.now();

    final rows = await (_db.select(
      _db.meterSchemes,
    )..where((s) => s.meterId.equals(meterId) & s.deletedAt.isNull())).get();
    final dropped = [
      for (final row in rows)
        if (!row.validFrom.isBefore(from)) row.id,
    ];
    if (dropped.isNotEmpty) {
      await (_db.update(
        _db.meterSchemes,
      )..where((s) => s.id.isIn(dropped))).write(
        MeterSchemesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    }

    final earlier = meter.schemes.where((c) => c.validFrom.isBefore(from));
    if (earlier.isEmpty || earlier.last.scheme != scheme) {
      await _insertScheme(
        meterId,
        MeterSchemeChange(scheme: scheme, validFrom: from),
        now,
      );
    }
  });

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.meters)..where((m) => m.id.equals(id))).write(
      MetersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> _insertScheme(
    String meterId,
    MeterSchemeChange change,
    DateTime now,
  ) => _db
      .into(_db.meterSchemes)
      .insert(
        MeterSchemesCompanion.insert(
          id: _ids.newId(),
          meterId: meterId,
          scheme: change.scheme.dbName,
          validFrom: change.validFrom,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

@Riverpod(keepAlive: true)
MeterRepository meterRepository(Ref ref) => DriftMeterRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
