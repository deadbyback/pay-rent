import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/properties/data/property_mapper.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/property_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_property_repository.g.dart';

class DriftPropertyRepository implements PropertyRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  SimpleSelectStatement<$PropertiesTable, PropertyRow> get _alive =>
      _db.select(_db.properties)..where((p) => p.deletedAt.isNull());

  @override
  Stream<List<Property>> watchAll() {
    final query = _alive..orderBy([(p) => OrderingTerm.asc(p.createdAt)]);
    return query.watch().map(
      (rows) => [for (final row in rows) row.toDomain()],
    );
  }

  @override
  Future<Property?> findById(String id) async {
    final query = _alive..where((p) => p.id.equals(id));
    final row = await query.getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Property> create(PropertyDraft draft) async {
    final now = _clock.now();
    final property = Property(
      id: _ids.newId(),
      name: draft.name,
      role: draft.role,
      address: draft.address,
      region: draft.region,
      city: draft.city,
      areaM2: draft.areaM2,
      residents: draft.residents,
      currency: draft.currency,
    );
    await _db
        .into(_db.properties)
        .insert(
          property.toCompanion().copyWith(
            id: Value(property.id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return property;
  }

  @override
  Future<void> update(Property property) async {
    await (_db.update(_db.properties)
          ..where((p) => p.id.equals(property.id) & p.deletedAt.isNull()))
        .write(property.toCompanion().copyWith(updatedAt: Value(_clock.now())));
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.properties)..where((p) => p.id.equals(id))).write(
      PropertiesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}

@Riverpod(keepAlive: true)
PropertyRepository propertyRepository(Ref ref) => DriftPropertyRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
