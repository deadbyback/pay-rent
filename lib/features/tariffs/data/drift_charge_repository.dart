import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_charge_repository.g.dart';

class DriftChargeRepository implements ChargeRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  JoinedSelectStatement<HasResultSet, dynamic> _select(
    Expression<bool> filter,
  ) {
    final charges = _db.charges;
    final rates = _db.tariffRates;
    return _db.select(charges).join([
        leftOuterJoin(
          rates,
          rates.chargeId.equalsExp(charges.id) & rates.deletedAt.isNull(),
        ),
      ])
      ..where(charges.deletedAt.isNull() & filter)
      ..orderBy([
        OrderingTerm.asc(charges.createdAt),
        OrderingTerm.asc(charges.id),
        OrderingTerm.asc(rates.validFrom),
      ]);
  }

  List<Charge> _group(List<TypedResult> rows) {
    final charges = <String, ChargeRow>{};
    final rates = <String, List<TariffRate>>{};
    for (final row in rows) {
      final charge = row.readTable(_db.charges);
      charges.putIfAbsent(charge.id, () => charge);
      final list = rates.putIfAbsent(charge.id, () => []);
      if (row.readTableOrNull(_db.tariffRates) case final rate?) {
        list.add(
          TariffRate(
            price: Decimal.parse(rate.price),
            validFrom: rate.validFrom,
          ),
        );
      }
    }
    return [
      for (final row in charges.values)
        Charge(
          id: row.id,
          propertyId: row.propertyId,
          kind: ChargeKind.fromDbName(row.kind),
          title: row.title,
          meterId: row.meterId,
          zone: TariffZone.fromDbName(row.zone),
          activeMonths: ActiveMonths(row.activeMonths),
          annualCapacity: switch (row.annualCapacity) {
            final text? => Decimal.tryParse(text),
            null => null,
          },
          rates: rates[row.id]!,
        ),
    ];
  }

  ChargesCompanion _companion(Charge charge) => ChargesCompanion(
    propertyId: Value(charge.propertyId),
    kind: Value(charge.kind.dbName),
    title: Value(charge.title),
    meterId: Value(charge.meterId),
    zone: Value(charge.zone.dbName),
    activeMonths: Value(charge.activeMonths.mask),
    annualCapacity: Value(
      charge.kind == ChargeKind.perCapacity
          ? charge.annualCapacity?.toString()
          : null,
    ),
  );

  @override
  Stream<List<Charge>> watchByProperty(String propertyId) =>
      _select(_db.charges.propertyId.equals(propertyId)).watch().map(_group);

  @override
  Future<List<Charge>> findByProperty(String propertyId) async =>
      _group(await _select(_db.charges.propertyId.equals(propertyId)).get());

  @override
  Stream<Charge?> watchById(String id) =>
      _select(_db.charges.id.equals(id))
          .watch()
          .map((rows) => _group(rows).firstOrNull);

  @override
  Future<Charge?> findById(String id) async =>
      _group(await _select(_db.charges.id.equals(id)).get()).firstOrNull;

  @override
  Future<Charge> create(ChargeDraft draft) {
    final charge = Charge(
      id: _ids.newId(),
      propertyId: draft.propertyId,
      kind: draft.kind,
      title: draft.title,
      meterId: draft.kind == ChargeKind.perUnit ? draft.meterId : null,
      zone: draft.kind == ChargeKind.perUnit ? draft.zone : TariffZone.any,
      activeMonths: draft.activeMonths,
      annualCapacity: draft.kind == ChargeKind.perCapacity
          ? draft.annualCapacity
          : null,
      rates: [TariffRate(price: draft.price, validFrom: draft.validFrom)],
    );
    if (charge.kind == ChargeKind.perUnit && charge.meterId == null) {
      throw ArgumentError.value(draft, 'draft', 'per-unit needs a meter');
    }
    return _db.transaction(() async {
      final now = _clock.now();
      await _db
          .into(_db.charges)
          .insert(
            _companion(charge).copyWith(
              id: Value(charge.id),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      await _insertRate(charge.id, draft.price, draft.validFrom, now);
      return charge;
    });
  }

  @override
  Future<void> update(Charge charge) async {
    await (_db.update(_db.charges)
          ..where((c) => c.id.equals(charge.id) & c.deletedAt.isNull()))
        .write(_companion(charge).copyWith(updatedAt: Value(_clock.now())));
  }

  Future<List<TariffRateRow>> _rates(String chargeId) => (_db.select(
    _db.tariffRates,
  )..where((r) => r.chargeId.equals(chargeId) & r.deletedAt.isNull())).get();

  Future<void> _softDeleteRates(List<String> ids, DateTime now) =>
      (_db.update(_db.tariffRates)..where((r) => r.id.isIn(ids))).write(
        TariffRatesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );

  @override
  Future<void> setRate(
    String chargeId,
    Decimal price, {
    required DateTime validFrom,
  }) => _db.transaction(() async {
    final now = _clock.now();
    final sameDay = [
      for (final r in await _rates(chargeId))
        if (r.validFrom == validFrom) r.id,
    ];
    if (sameDay.isNotEmpty) await _softDeleteRates(sameDay, now);
    await _insertRate(chargeId, price, validFrom, now);
  });

  @override
  Future<void> deleteRate(String chargeId, {required DateTime validFrom}) =>
      _db.transaction(() async {
        final rates = await _rates(chargeId);
        final target = [
          for (final r in rates)
            if (r.validFrom == validFrom) r.id,
        ];
        if (target.isEmpty) return;
        if (rates.length - target.length < 1) {
          throw StateError('A charge needs at least one rate');
        }
        await _softDeleteRates(target, _clock.now());
      });

  @override
  Future<void> reassignMeter(String fromMeterId, String toMeterId) async {
    await (_db.update(_db.charges)
          ..where((c) => c.meterId.equals(fromMeterId) & c.deletedAt.isNull()))
        .write(
          ChargesCompanion(
            meterId: Value(toMeterId),
            updatedAt: Value(_clock.now()),
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.charges)..where((c) => c.id.equals(id))).write(
      ChargesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> _insertRate(
    String chargeId,
    Decimal price,
    DateTime validFrom,
    DateTime now,
  ) => _db
      .into(_db.tariffRates)
      .insert(
        TariffRatesCompanion.insert(
          id: _ids.newId(),
          chargeId: chargeId,
          price: price.toString(),
          validFrom: validFrom,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

@Riverpod(keepAlive: true)
ChargeRepository chargeRepository(Ref ref) => DriftChargeRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
