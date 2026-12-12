import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';
import 'package:pay_rent/features/sync/data/sync_prefs.dart';
import 'package:pay_rent/features/sync/data/sync_service.dart';
import 'package:pay_rent/features/sync/domain/sync_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';
import 'sync_fixtures.dart';

void main() {
  late AppDatabase db;
  late FakeGateway server;
  late SharedPreferencesWithCache prefs;
  late SyncPrefs syncPrefs;
  late SyncService service;
  final errors = <Object>[];

  setUp(() async {
    db = createTestDatabase();
    server = FakeGateway();
    prefs = await createTestPreferences();
    syncPrefs = SyncPrefs(prefs);
    await syncPrefs.setEnabled(on: true);
    errors.clear();
    service = SyncService(
      db: db,
      api: server,
      prefs: syncPrefs,
      clock: FakeClock(DateTime.utc(2026, 12, 2, 9)),
      onError: (e, _) => errors.add(e),
    );
  });

  tearDown(() async {
    await service.dispose();
    await db.close();
    expect(errors, isEmpty);
  });

  group('push', () {
    test(
      'sends the queue parents first, with the photos rows point at',
      () async {
        await addProperty(db, 'p1');
        await addPhoto(db, 'ph1');
        await addMeter(db, 'm1', 'p1');
        await addReading(db, 'r1', 'm1', photoId: 'ph1');

        await service.sync();

        expect(server.pushes, hasLength(1));
        final sent = server.pushes.single;
        expect(
          [for (final c in sent) c.table],
          ['properties', 'photos', 'meters', 'readings'],
        );
        // The photo says which property it belongs to; nothing else does.
        expect(
          {for (final c in sent) c.table: c.propertyId},
          {
            'properties': null,
            'photos': 'p1',
            'meters': null,
            'readings': null,
          },
        );
        expect(await outbox(db), isEmpty);
        expect(service.state.phase, SyncPhase.idle);
        expect(service.state.lastSyncedAt, DateTime.utc(2026, 12, 2, 9));
      },
    );

    test('writes rows the way the API describes them', () async {
      await addProperty(db, 'p1');
      await addMeter(db, 'm1', 'p1');
      await addReading(db, 'r1', 'm1');

      await service.sync();

      final rows = {for (final c in server.pushes.single) c.table: c.row};
      expect(rows['readings'], {
        'id': 'r1',
        'meter_id': 'm1',
        'taken_at': '2026-12-05T00:00:00.000Z',
        'value': '101.500',
        'value_night': null,
        'source': 'manual',
        'photo_id': null,
        'note': null,
        'created_at': '2026-12-01T10:00:00.000Z',
        'updated_at': '2026-12-01T10:00:00.000Z',
        'deleted_at': null,
      });
      expect(rows['properties']!['residents'], 1);
      expect(rows['properties']!['role'], 'own');
      expect(rows['meters']!['property_id'], 'p1');
    });

    test('a photo no row points at stays home and leaves the queue', () async {
      await addPhoto(db, 'lonely');

      await service.sync();

      expect(server.pushes, isEmpty);
      expect(await outbox(db), isEmpty);
    });

    test('a row edited while it is being sent stays queued', () async {
      await addProperty(db, 'p1');
      var edited = false;
      server.onPush = (changes) {
        // The user edits the name while the request is on its way.
        if (!edited) {
          edited = true;
          unawaited(
            db.customStatement(
              "UPDATE properties SET name = 'Edited', "
              "updated_at = '2026-12-01T11:00:00.000Z' WHERE id = 'p1'",
            ),
          );
        }
        return [
          for (final _ in changes) const PushResult(status: PushStatus.applied),
        ];
      };

      await service.sync();

      // The second push in the same run took the edit.
      expect(server.pushes, hasLength(2));
      expect(server.pushes.last.single.row['name'], 'Edited');
      expect(await outbox(db), isEmpty);
    });

    test('takes the server row when it has a newer one', () async {
      await addProperty(db, 'p1');
      server.onPush = (changes) => [
        PushResult(
          status: PushStatus.stale,
          serverRow: propertyRow(
            'p1',
            name: 'From the other phone',
            updatedAt: '2026-12-01T12:00:00.000Z',
          ),
        ),
      ];

      await service.sync();

      final row = await db
          .customSelect('SELECT name, role FROM properties')
          .getSingle();
      expect(row.read<String>('name'), 'From the other phone');
      expect(row.read<String>('role'), 'tenant');
      expect(await outbox(db), isEmpty);
    });

    test('rows the server refuses are dropped and counted', () async {
      await addProperty(db, 'p1');
      await addMeter(db, 'm1', 'p1');
      server.onPush = (changes) => [
        const PushResult(status: PushStatus.applied),
        const PushResult(status: PushStatus.invalid, error: 'bad_field:unit'),
      ];

      await service.sync();

      expect(await outbox(db), isEmpty);
      expect(service.state.phase, SyncPhase.idle);
      expect(service.state.rejected, 1);
    });

    test(
      'a duplicate reading is replaced by the winner and submissions follow',
      () async {
        await addProperty(db, 'p1');
        await addMeter(db, 'm1', 'p1');
        await addReading(db, 'mine', 'm1');
        await db.customStatement(
          'INSERT INTO submissions (id, meter_id, reading_id, submitted_at, '
          "created_at, updated_at) VALUES ('s1', 'm1', 'mine', "
          "'2026-12-05T08:00:00.000Z', '2026-12-05T08:00:00.000Z', "
          "'2026-12-05T08:00:00.000Z')",
        );
        // The server already holds another reading of that day and keeps it.
        server.onPush = (changes) => [
          for (final c in changes)
            if (c.table == 'readings')
              PushResult(
                status: PushStatus.duplicate,
                winnerId: 'theirs',
                serverRow: readingRow(
                  'mine',
                  'm1',
                  deletedAt: '2026-12-01T10:00:00.000Z',
                ),
              )
            else
              const PushResult(status: PushStatus.applied),
        ];
        server.pages.add(
          PullPage(
            changes: [
              pulled(
                'readings',
                'p1',
                readingRow('theirs', 'm1', value: '102'),
              ),
            ],
            revoked: const [],
            cursor: 'c1',
            hasMore: false,
          ),
        );

        await service.sync();

        final submission = await db
            .customSelect('SELECT reading_id FROM submissions')
            .getSingle();
        expect(submission.read<String>('reading_id'), 'theirs');
        // The move is a change like any other: it goes to the server next.
        expect(server.pushes.last.map((c) => c.table), ['submissions']);
      },
    );
  });

  group('pull', () {
    test('applies rows without sending them back', () async {
      server.pages.add(
        PullPage(
          changes: [
            pulled('properties', 'p9', propertyRow('p9')),
            pulled('meters', 'p9', meterRow('m9', 'p9')),
            pulled('readings', 'p9', readingRow('r9', 'm9')),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();

      expect(await outbox(db), isEmpty);
      expect(server.pushes, isEmpty);
      final reading = await db
          .customSelect('SELECT * FROM readings')
          .getSingle();
      expect(reading.read<String>('value'), '7.5');
      expect(reading.read<String>('taken_at'), '2026-12-05T00:00:00.000Z');
      expect(syncPrefs.cursor, 'c1');
      // And the app's own queries read them.
      final meters = await db.select(db.meters).get();
      expect(meters.single.fractionDigits, 3);
      expect(meters.single.installedAt, DateTime.utc(2026, 11));
    });

    test('follows has_more and remembers where it got to', () async {
      server.pages
        ..add(
          PullPage(
            changes: [pulled('properties', 'p9', propertyRow('p9'))],
            revoked: const [],
            cursor: 'c1',
            hasMore: true,
          ),
        )
        ..add(
          PullPage(
            changes: [pulled('meters', 'p9', meterRow('m9', 'p9'))],
            revoked: const [],
            cursor: 'c2',
            hasMore: false,
          ),
        );

      await service.sync();

      expect(server.pullCursors, [null, 'c1']);
      expect(syncPrefs.cursor, 'c2');
      expect(await db.select(db.meters).get(), hasLength(1));
    });

    test('a photo from the server has no file here', () async {
      server.pages.add(
        PullPage(
          changes: [
            pulled('properties', 'p9', propertyRow('p9')),
            pulled('photos', 'p9', {
              'id': 'ph9',
              'sha256': 'cd' * 32,
              'taken_at': '2026-12-01T10:00:00.000Z',
              'created_at': '2026-12-01T10:00:00.000Z',
              'updated_at': '2026-12-01T10:00:00.000Z',
              'deleted_at': null,
            }),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();

      final photo = await db.select(db.photos).getSingle();
      expect(photo.path, '');
      expect(photo.sha256, 'cd' * 32);
    });

    test('keeps a local change that is newer than the server row', () async {
      await addProperty(db, 'p1');
      await service.sync();
      expect(await outbox(db), isEmpty);
      server.pages.add(
        PullPage(
          changes: [
            pulled(
              'properties',
              'p1',
              propertyRow(
                'p1',
                name: 'Older',
                updatedAt: '2026-12-01T09:00:00.000Z',
              ),
            ),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );
      // The user edits the row while the pull is on its way.
      server.beforePull = () => db.customStatement(
        "UPDATE properties SET name = 'Mine', "
        "updated_at = '2026-12-01T12:00:00.000Z' WHERE id = 'p1'",
      );

      await service.sync();

      final property = await db.select(db.properties).getSingle();
      expect(property.name, 'Mine');
      // It was sent afterwards, so the server has it too.
      expect(server.pushes.last.single.row['name'], 'Mine');
      expect(await outbox(db), isEmpty);
    });

    test('takes the server row over an unqueued local one', () async {
      await addProperty(db, 'p1');
      await service.sync();
      server.pages.add(
        PullPage(
          changes: [
            pulled(
              'properties',
              'p1',
              propertyRow(
                'p1',
                name: 'Renamed',
                updatedAt: '2026-12-01T09:00:00.000Z',
              ),
            ),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();

      expect(
        await db.select(db.properties).getSingle().then((p) => p.name),
        'Renamed',
      );
    });

    test("the app's queries see rows that arrive", () async {
      final seen = <int>[];
      final sub = db
          .select(db.meters)
          .watch()
          .listen((rows) => seen.add(rows.length));
      await pumpEventQueue();
      server.pages.add(
        PullPage(
          changes: [
            pulled('properties', 'p9', propertyRow('p9')),
            pulled('meters', 'p9', meterRow('m9', 'p9')),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();
      await pumpEventQueue();

      expect(seen, [0, 1]);
      await sub.cancel();
    });

    test('a child may come before the meter that replaces it', () async {
      final old = meterRow('m1', 'p9')..['replaced_by_id'] = 'm2';
      server.pages.add(
        PullPage(
          changes: [
            pulled('properties', 'p9', propertyRow('p9')),
            pulled('meters', 'p9', old),
            pulled('meters', 'p9', meterRow('m2', 'p9')),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();

      expect(await db.select(db.meters).get(), hasLength(2));
      expect(service.state.phase, SyncPhase.idle);
    });
  });

  group('outcomes', () {
    test('does nothing when sync is off', () async {
      await syncPrefs.setEnabled(on: false);
      await addProperty(db, 'p1');

      await service.sync();

      expect(server.pushes, isEmpty);
      expect(service.state.phase, SyncPhase.off);
      expect(await outbox(db), ['properties/p1']);
    });

    test('does nothing in a build without a server', () async {
      server.configured = false;
      await service.sync();
      expect(service.state.phase, SyncPhase.off);
    });

    test('reports why it failed and keeps the queue', () async {
      await addProperty(db, 'p1');
      final cases = {
        const ApiUnreachable('x'): SyncProblem.offline,
        const SignInRequired(): SyncProblem.signInRequired,
        const ApiException(426, 'upgrade_required'):
            SyncProblem.upgradeRequired,
        const ApiException(500, 'internal'): SyncProblem.server,
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        server.failure = key;
        await service.sync();
        expect(service.state.phase, SyncPhase.error, reason: '$key');
        expect(service.state.problem, value, reason: '$key');
        expect(await outbox(db), ['properties/p1']);
      }
      // And recovers.
      await service.sync();
      expect(service.state.phase, SyncPhase.idle);
      expect(service.state.problem, isNull);
    });

    test('not signed in', () async {
      server.session = null;
      await service.sync();
      expect(service.state.problem, SyncProblem.signInRequired);
    });

    test('a failure of its own is reported, not thrown', () async {
      server.pages.add(
        PullPage(
          changes: [
            pulled('readings', 'p9', readingRow('r9', 'no-such-meter')),
          ],
          revoked: const [],
          cursor: 'c1',
          hasMore: false,
        ),
      );

      await service.sync();

      expect(service.state.problem, SyncProblem.server);
      expect(errors, hasLength(1));
      errors.clear();
      expect(syncPrefs.cursor, isNull);
    });

    test(
      'calls during a run make one more run, not a second at once',
      () async {
        await addProperty(db, 'p1');
        final first = service.sync();
        final second = service.sync();
        await Future.wait([first, second]);
        expect(server.pushes, hasLength(1));
        // The second call only asked for another look at the server.
        expect(server.pullCursors, hasLength(2));
      },
    );
  });

  group('accounts', () {
    test('another account starts from nothing', () async {
      await addProperty(db, 'p1');
      await service.sync();
      expect(await outbox(db), isEmpty);
      expect(syncPrefs.account, 'user-1');
      await syncPrefs.setCursor('old');

      server.session = Session(
        accessToken: 'b',
        accessExpiresAt: DateTime.utc(2030),
        refreshToken: 'r2',
        userId: 'user-2',
        email: 'b@example.com',
      );
      await service.sync();

      // Everything went to the new account, and its changes came from the
      // start.
      expect(server.pushes.last.map((c) => c.table), ['properties']);
      expect(server.pullCursors.last, isNull);
      expect(syncPrefs.account, 'user-2');
    });
  });
}
