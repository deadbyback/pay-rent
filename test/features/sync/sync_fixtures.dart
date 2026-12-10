import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';

/// A server that is whatever the test makes it.
class FakeGateway implements SyncGateway {
  @override
  bool configured = true;

  Session? session = Session(
    accessToken: 'a',
    accessExpiresAt: DateTime.utc(2030),
    refreshToken: 'r',
    userId: 'user-1',
    email: 'a@example.com',
  );

  /// Every request, in order.
  final pushes = <List<PushChange>>[];
  final pullCursors = <String?>[];

  /// What a push answers; by default every row is applied.
  List<PushResult> Function(List<PushChange> changes) onPush = (changes) => [
    for (final _ in changes) const PushResult(status: PushStatus.applied),
  ];

  /// Pages `pull` answers with, in order; then an empty one.
  final pages = <PullPage>[];

  /// Runs when a pull arrives: the user does something meanwhile.
  void Function()? beforePull;

  /// Thrown instead of an answer, once.
  Object? failure;

  @override
  Future<Session?> currentSession() async => session;

  @override
  Future<List<PushResult>> push(List<PushChange> changes) async {
    _maybeFail();
    pushes.add(changes);
    return onPush(changes);
  }

  @override
  Future<PullPage> pull({String? cursor, int limit = 500}) async {
    _maybeFail();
    beforePull?.call();
    beforePull = null;
    pullCursors.add(cursor);
    if (pages.isNotEmpty) return pages.removeAt(0);
    return PullPage(
      changes: const [],
      revoked: const [],
      cursor: cursor ?? 'c0',
      hasMore: false,
    );
  }

  void _maybeFail() {
    if (failure case final error?) {
      failure = null;
      // The fake throws whatever a test queues: exceptions of every kind.
      // ignore: only_throw_errors
      throw error;
    }
  }
}

final t0 = DateTime.utc(2026, 12, 1, 10);

Future<void> addProperty(AppDatabase db, String id, {DateTime? at}) => db
    .into(db.properties)
    .insert(
      PropertiesCompanion.insert(
        id: id,
        name: 'Flat',
        role: 'own',
        createdAt: t0,
        updatedAt: at ?? t0,
      ),
    );

Future<void> addMeter(
  AppDatabase db,
  String id,
  String propertyId, {
  String? initialPhotoId,
}) => db
    .into(db.meters)
    .insert(
      MetersCompanion.insert(
        id: id,
        propertyId: propertyId,
        type: 'gas',
        unit: 'm3',
        digits: 5,
        installedAt: t0,
        initialValue: '100.000',
        initialPhotoId: Value(initialPhotoId),
        createdAt: t0,
        updatedAt: t0,
      ),
    );

Future<void> addPhoto(AppDatabase db, String id) => db
    .into(db.photos)
    .insert(
      PhotosCompanion.insert(
        id: id,
        path: '$id.jpg',
        sha256: 'ab' * 32,
        takenAt: t0,
        createdAt: t0,
        updatedAt: t0,
      ),
    );

Future<void> addReading(
  AppDatabase db,
  String id,
  String meterId, {
  int day = 5,
  String value = '101.500',
  String? photoId,
  DateTime? at,
}) => db
    .into(db.readings)
    .insert(
      ReadingsCompanion.insert(
        id: id,
        meterId: meterId,
        takenAt: DateTime.utc(2026, 12, day),
        value: value,
        source: 'manual',
        photoId: Value(photoId),
        createdAt: t0,
        updatedAt: at ?? t0,
      ),
    );

Future<List<String>> outbox(AppDatabase db) async => [
  for (final row
      in await db
          .customSelect(
            'SELECT table_name, row_id FROM sync_outbox ORDER BY seq',
          )
          .get())
    '${row.read<String>('table_name')}/${row.read<String>('row_id')}',
];

/// A row as the server sends it.
Map<String, Object?> readingRow(
  String id,
  String meterId, {
  String value = '7.5',
  String updatedAt = '2026-12-01T10:00:00.000Z',
  String? deletedAt,
  int day = 5,
}) => {
  'id': id,
  'meter_id': meterId,
  'taken_at': '2026-12-${day.toString().padLeft(2, '0')}T00:00:00.000Z',
  'value': value,
  'value_night': null,
  'source': 'manual',
  'photo_id': null,
  'note': null,
  'created_at': '2026-12-01T10:00:00.000Z',
  'updated_at': updatedAt,
  'deleted_at': deletedAt,
};

Map<String, Object?> propertyRow(
  String id, {
  String name = 'Server flat',
  String updatedAt = '2026-12-01T10:00:00.000Z',
}) => {
  'id': id,
  'name': name,
  'address': null,
  'region_code': null,
  'city': null,
  'area_m2': '54.3',
  'residents': 2,
  'currency': 'UAH',
  'role': 'tenant',
  'created_at': '2026-12-01T10:00:00.000Z',
  'updated_at': updatedAt,
  'deleted_at': null,
};

Map<String, Object?> meterRow(String id, String propertyId) => {
  'id': id,
  'property_id': propertyId,
  'type': 'cold_water',
  'unit': 'm3',
  'serial': null,
  'digits': 5,
  'fraction_digits': 3,
  'installed_at': '2026-11-01T00:00:00.000Z',
  'initial_value': '10',
  'initial_value_night': null,
  'initial_photo_id': null,
  'replaced_by_id': null,
  'supplier_id': null,
  'supplier_name': null,
  'supplier_account': null,
  'supplier_link': null,
  'submit_from_day': null,
  'submit_to_day': null,
  'created_at': '2026-12-01T10:00:00.000Z',
  'updated_at': '2026-12-01T10:00:00.000Z',
  'deleted_at': null,
};

PulledChange pulled(
  String table,
  String propertyId,
  Map<String, Object?> row,
) => PulledChange(table: table, propertyId: propertyId, version: 1, row: row);
