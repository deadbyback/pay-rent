import 'dart:async';

import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/sync_prefs.dart';
import 'package:pay_rent/features/sync/data/sync_tables.dart';
import 'package:pay_rent/features/sync/domain/sync_state.dart';

/// A change waiting in the queue (`sync_outbox`).
class _Entry {
  const new(this.seq, this.table, this.rowId);

  final int seq;
  final SyncTable table;
  final String rowId;
}

/// A row on its way to the server.
class _Item {
  const new({
    required this.table,
    required this.rowId,
    required this.row,
    this.seq,
    this.propertyId,
  });

  final SyncTable table;
  final String rowId;
  final Map<String, Object?> row;

  /// The queue position it was read at; null for a row sent along without
  /// being queued (the photo of a reading).
  final int? seq;
  final String? propertyId;
}

/// Sends the phone's changes to the server and applies the server's
/// changes here (BACKEND.md §7.7, ADR-0012).
///
/// A run pushes the whole queue, pulls until the server has nothing more,
/// then pushes what changed meanwhile. Rows are whole; the later
/// `updated_at` wins. Changes made on this phone are found in the queue
/// that SQLite triggers fill, so nothing else needs to know about sync.
class SyncService {
  new({
    required this._db,
    required this._api,
    required this._prefs,
    required this._clock,
    this.onError,
  });

  /// Rows per push, below the server's 500.
  static const batchSize = 200;

  static const _maxBatches = 100;
  static const _maxPages = 1000;

  final AppDatabase _db;
  final SyncGateway _api;
  final SyncPrefs _prefs;
  final Clock _clock;

  /// Told about failures that are not the network's or the server's fault,
  /// such as a row that does not fit the database.
  final void Function(Object error, StackTrace stack)? onError;

  final _states = StreamController<SyncState>.broadcast();
  late var _state = SyncState(lastSyncedAt: _prefs.lastSynced);
  Future<void>? _running;
  var _again = false;
  var _rejected = 0;

  SyncState get state => _state;

  Stream<SyncState> get states => _states.stream;

  /// Whether the build has a server and the user switched sync on.
  bool get active => _api.configured && _prefs.enabled;

  void _emit(SyncState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  /// Runs a sync, or asks the run in progress to go once more when it
  /// finishes. Never throws: the outcome is in [state].
  Future<void> sync() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        await _run();
      } while (_again);
    } finally {
      _running = null;
    }
  }

  Future<void> _run() async {
    if (!active) {
      _emit(_state.copyWith(phase: SyncPhase.off, clearProblem: true));
      return;
    }
    _emit(_state.copyWith(phase: SyncPhase.syncing, clearProblem: true));
    _rejected = 0;
    try {
      final session = await _api.currentSession();
      if (session == null) throw const SignInRequired();
      await _useAccount(session.userId);
      await _pushAll();
      await _pullAll();
      // Edits made while pulling.
      await _pushAll();
      final now = _clock.now();
      await _prefs.setLastSynced(now);
      _emit(
        SyncState(
          phase: SyncPhase.idle,
          lastSyncedAt: now,
          rejected: _rejected,
        ),
      );
    } on SignInRequired {
      _fail(SyncProblem.signInRequired);
    } on ApiUnreachable {
      _fail(SyncProblem.offline);
    } on ApiException catch (e) {
      _fail(
        e.upgradeRequired ? SyncProblem.upgradeRequired : SyncProblem.server,
      );
    } on Object catch (e, stack) {
      _fail(SyncProblem.server);
      onError?.call(e, stack);
    }
  }

  void _fail(SyncProblem problem) => _emit(
    _state.copyWith(
      phase: SyncPhase.error,
      problem: problem,
      rejected: _rejected,
    ),
  );

  Future<void> dispose() async => await _states.close();

  /// Number of changes waiting to be sent.
  Future<int> pending() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM sync_outbox',
          readsFrom: {_db.syncOutbox},
        )
        .getSingle();
    return row.read<int>('n');
  }

  /// The queue and the cursor belong to one account. Signing in to
  /// another one starts over: the new account has seen none of this
  /// phone's rows, and none of its changes.
  Future<void> _useAccount(String userId) async {
    final known = _prefs.account;
    if (known == userId) return;
    if (known != null) {
      await _prefs.setCursor(null);
      await _db.transaction(() async {
        for (final table in syncTables) {
          await _db.customStatement(
            'INSERT OR REPLACE INTO sync_outbox (table_name, row_id) '
            "SELECT '${table.name}', id FROM \"${table.name}\"",
          );
        }
      });
      _db.notifyUpdates({const TableUpdate('sync_outbox')});
    }
    await _prefs.setAccount(userId);
  }

  // ───────────────────────────── push ─────────────────────────────

  static final String _rank = () {
    final whens = [
      for (final (i, t) in syncTables.indexed) "WHEN '${t.name}' THEN $i",
    ];
    return 'CASE table_name ${whens.join(' ')} ELSE ${syncTables.length} END';
  }();

  Future<void> _pushAll() async {
    for (var batch = 0; batch < _maxBatches; batch++) {
      final entries = await _nextEntries();
      if (entries.isEmpty) return;
      final items = await _items(entries);
      if (items.isEmpty) continue;
      final results = await _api.push([
        for (final item in items)
          PushChange(
            table: item.table.name,
            row: item.row,
            propertyId: item.propertyId,
          ),
      ]);
      if (results.length != items.length) {
        throw const ApiException(200, 'bad_response');
      }
      await _settle(items, results);
    }
  }

  /// Oldest changes, parents first so a child never reaches the server
  /// before its parent.
  Future<List<_Entry>> _nextEntries() async {
    final rows = await _db
        .customSelect(
          'SELECT seq, table_name, row_id FROM sync_outbox '
          'ORDER BY $_rank, seq LIMIT ?',
          variables: [Variable.withInt(batchSize)],
          readsFrom: {_db.syncOutbox},
        )
        .get();
    final entries = <_Entry>[];
    for (final row in rows) {
      final table = syncTableNamed(row.read<String>('table_name'));
      final seq = row.read<int>('seq');
      final id = row.read<String>('row_id');
      if (table == null) {
        // A table this version does not know: nothing can send it.
        await _acknowledge(row.read<String>('table_name'), id, seq);
        continue;
      }
      entries.add(_Entry(seq, table, id));
    }
    return entries;
  }

  Future<List<_Item>> _items(List<_Entry> entries) async {
    final items = <_Item>[];
    final seen = <String>{};
    for (final table in syncTables) {
      final wanted = [
        for (final e in entries)
          if (e.table == table) e,
      ];
      if (wanted.isEmpty) continue;
      final rows = await _load(table, [for (final e in wanted) e.rowId]);
      for (final entry in wanted) {
        final row = rows[entry.rowId];
        if (row == null) {
          // Gone (a restore replaced the database): nothing to send.
          await _acknowledge(table.name, entry.rowId, entry.seq);
          continue;
        }
        String? propertyId;
        if (table.name == 'photos') {
          propertyId = await _photoProperty(entry.rowId);
          if (propertyId == null) {
            // Not used by any row yet. It travels with the first row that
            // points at it.
            await _acknowledge(table.name, entry.rowId, entry.seq);
            continue;
          }
        }
        seen.add('${table.name}/${entry.rowId}');
        items.add(
          _Item(
            table: table,
            rowId: entry.rowId,
            row: _encode(table, row),
            seq: entry.seq,
            propertyId: propertyId,
          ),
        );
      }
    }
    items.addAll(await _photosOf(items, seen));
    return items;
  }

  /// The photos the rows point at, so the server has them before the rows
  /// that refer to them.
  Future<List<_Item>> _photosOf(List<_Item> items, Set<String> seen) async {
    final ids = <String>{};
    for (final item in items) {
      for (final column in item.table.photoColumns) {
        if (item.row[column] case final String id) {
          if (!seen.contains('photos/$id')) ids.add(id);
        }
      }
    }
    if (ids.isEmpty) return const [];
    final table = syncTableNamed('photos')!;
    final rows = await _load(table, ids.toList());
    final extra = <_Item>[];
    for (final MapEntry(key: id, value: row) in rows.entries) {
      final propertyId = await _photoProperty(id);
      if (propertyId == null) continue;
      extra.add(
        _Item(
          table: table,
          rowId: id,
          row: _encode(table, row),
          propertyId: propertyId,
        ),
      );
    }
    return extra;
  }

  Future<String?> _photoProperty(String photoId) async {
    final rows = await _db
        .customSelect(
          'SELECT property_id FROM ( '
          'SELECT m.property_id AS property_id FROM readings r '
          'JOIN meters m ON m.id = r.meter_id WHERE r.photo_id = ? '
          'UNION ALL SELECT property_id FROM meters '
          'WHERE initial_photo_id = ? '
          'UNION ALL SELECT m.property_id FROM submissions s '
          'JOIN meters m ON m.id = s.meter_id WHERE s.photo_id = ?) LIMIT 1',
          variables: [
            Variable.withString(photoId),
            Variable.withString(photoId),
            Variable.withString(photoId),
          ],
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<String>('property_id');
  }

  Future<Map<String, Map<String, Object?>>> _load(
    SyncTable table,
    List<String> ids,
  ) async {
    final marks = List.filled(ids.length, '?').join(', ');
    final rows = await _db
        .customSelect(
          'SELECT * FROM "${table.name}" WHERE id IN ($marks)',
          variables: [for (final id in ids) Variable.withString(id)],
        )
        .get();
    return {for (final row in rows) row.read<String>('id'): row.data};
  }

  /// Acts on the server's answers: sent rows leave the queue, rows the
  /// server already had in a newer form are taken from it.
  Future<void> _settle(List<_Item> items, List<PushResult> results) async {
    final theirs = <({String table, Map<String, Object?> row})>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final result = results[i];
      switch (result.status) {
        case PushStatus.applied:
          break;
        case PushStatus.stale || PushStatus.duplicate:
          if (result.serverRow case final row?) {
            theirs.add((table: item.table.name, row: row));
          }
        case PushStatus.invalid || PushStatus.forbidden:
          // Sending it again changes nothing.
          _rejected++;
      }
    }
    // Before leaving the queue, so a row edited since it was read is not
    // overwritten by an older answer.
    if (theirs.isNotEmpty) await _apply(theirs);
    for (final item in items) {
      if (item.seq case final seq?) {
        await _acknowledge(item.table.name, item.rowId, seq);
      }
    }
  }

  /// Removes a row from the queue unless it was changed again after [seq].
  Future<void> _acknowledge(String table, String rowId, int seq) =>
      _db.customStatement(
        'DELETE FROM sync_outbox '
        'WHERE table_name = ? AND row_id = ? AND seq <= ?',
        [table, rowId, seq],
      );

  // ───────────────────────────── pull ─────────────────────────────

  Future<void> _pullAll() async {
    var cursor = _prefs.cursor;
    for (var page = 0; page < _maxPages; page++) {
      final answer = await _api.pull(cursor: cursor);
      await _apply([
        for (final c in answer.changes) (table: c.table, row: c.row),
      ]);
      // Properties in answer.revoked are not removed: until properties can
      // be shared (stage 4) nobody takes access away, and deleting a
      // person's data on a hint is not worth the risk.
      cursor = answer.cursor;
      await _prefs.setCursor(cursor);
      if (!answer.hasMore) return;
    }
  }

  // ───────────────────────────── apply ─────────────────────────────

  /// Writes rows received from the server. While a row is held in
  /// `sync_applying` the triggers do not queue what is written, so it does
  /// not go back. A row with an unsent change that is newer than the
  /// server's stays as it is: it wins when it is sent.
  Future<void> _apply(
    List<({String table, Map<String, Object?> row})> rows,
  ) async {
    if (rows.isEmpty) return;
    final touched = <String>{};
    await _db.transaction(() async {
      // Rows of one page may refer to each other in any order (a meter to
      // the one that replaces it).
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      await _db.customStatement(
        'INSERT OR REPLACE INTO sync_applying (id) VALUES (1)',
      );
      for (final (:table, :row) in rows) {
        final spec = syncTableNamed(table);
        if (spec == null) continue;
        if (!await _shouldReplace(spec, row)) continue;
        await _upsert(spec, row);
        touched.add(spec.name);
      }
      await _db.customStatement('DELETE FROM sync_applying');
    });
    _db.notifyUpdates({for (final t in touched) TableUpdate(t)});
    if (touched.contains('readings')) await _repointMergedReadings();
  }

  Future<bool> _shouldReplace(SyncTable table, Map<String, Object?> row) async {
    final id = row['id']! as String;
    final local = await _db
        .customSelect(
          'SELECT updated_at, (SELECT COUNT(*) FROM sync_outbox '
          'WHERE table_name = ? AND row_id = ?) AS queued '
          'FROM "${table.name}" WHERE id = ?',
          variables: [
            Variable.withString(table.name),
            Variable.withString(id),
            Variable.withString(id),
          ],
        )
        .getSingleOrNull();
    if (local == null || local.read<int>('queued') == 0) return true;
    final mine = DateTime.parse(local.read<String>('updated_at'));
    final theirs = DateTime.parse(row['updated_at']! as String);
    return !mine.isAfter(theirs);
  }

  Future<void> _upsert(SyncTable table, Map<String, Object?> row) async {
    final names = [
      'id',
      for (final c in table.columns) c.name,
      'created_at',
      'updated_at',
      'deleted_at',
    ];
    final values = <Object?>[
      for (final name in names) _decodeValue(table, name, row[name]),
    ];
    final locals = table.localDefaults.entries.toList();
    final update = [
      for (final name in names)
        if (name != 'id' && name != 'created_at') '"$name" = excluded."$name"',
    ];
    final columns = [...names, for (final l in locals) l.key];
    await _db.customStatement(
      'INSERT INTO "${table.name}" '
      '(${columns.map((n) => '"$n"').join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')}) '
      'ON CONFLICT(id) DO UPDATE SET ${update.join(', ')}',
      [...values, for (final l in locals) l.value],
    );
  }

  /// Two phones wrote the reading of one day: the server kept one and
  /// turned the other into a deletion. A submission that points at the
  /// deleted one is moved to the survivor.
  Future<void> _repointMergedReadings() async {
    final now = _clock.now().toUtc().toIso8601String();
    // The live reading of the same meter and day.
    const survivor =
        'SELECT live.id FROM readings gone JOIN readings live '
        'ON live.meter_id = gone.meter_id AND live.taken_at = gone.taken_at '
        'AND live.deleted_at IS NULL AND live.id <> gone.id '
        'WHERE gone.id = submissions.reading_id LIMIT 1';
    await _db.customStatement(
      'UPDATE submissions SET updated_at = ?, reading_id = ($survivor) '
      'WHERE reading_id IN '
      '(SELECT id FROM readings WHERE deleted_at IS NOT NULL) '
      'AND ($survivor) IS NOT NULL',
      [now],
    );
    _db.notifyUpdates({const TableUpdate('submissions')});
  }

  // ───────────────────────────── codec ─────────────────────────────

  /// A local row as the API wants it.
  Map<String, Object?> _encode(SyncTable table, Map<String, Object?> data) => {
    'id': data['id'],
    for (final c in table.columns) c.name: _encodeValue(c, data[c.name]),
    'created_at': _encodeTime(data['created_at']),
    'updated_at': _encodeTime(data['updated_at']),
    'deleted_at': _encodeTime(data['deleted_at']),
  };

  Object? _encodeValue(SyncColumn column, Object? value) {
    if (value == null) return null;
    return switch (column.kind) {
      SyncKind.time => _encodeTime(value),
      SyncKind.boolean => value == 1 || value == true,
      SyncKind.text || SyncKind.decimal || SyncKind.integer => value,
    };
  }

  /// UTC with milliseconds, whatever way the database wrote the moment.
  static String? _encodeTime(Object? value) {
    if (value == null) return null;
    final moment = DateTime.parse(value as String);
    return DateTime.fromMillisecondsSinceEpoch(
      moment.millisecondsSinceEpoch,
      isUtc: true,
    ).toIso8601String();
  }

  /// A value of the API's row as the database stores it.
  Object? _decodeValue(SyncTable table, String name, Object? value) {
    if (value == null) return null;
    if (name == 'created_at' || name == 'updated_at' || name == 'deleted_at') {
      return _encodeTime(value);
    }
    if (name == 'id') return value;
    final column = table.columns.firstWhere((c) => c.name == name);
    return switch (column.kind) {
      SyncKind.time => _encodeTime(value),
      SyncKind.boolean => (value as bool) ? 1 : 0,
      SyncKind.text || SyncKind.decimal || SyncKind.integer => value,
    };
  }
}
