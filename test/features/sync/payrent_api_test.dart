import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';

import '../../helpers/fakes.dart';

http.Response json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, Object?> authBody({
  String access = 'access-2',
  String refresh = 'refresh-2',
  DateTime? expires,
  bool isNew = false,
}) => {
  'token_type': 'Bearer',
  'access_token': access,
  'access_expires_at': (expires ?? DateTime.utc(2026, 11, 29, 10, 15))
      .toIso8601String(),
  'refresh_token': refresh,
  'refresh_expires_at': DateTime.utc(2027).toIso8601String(),
  'session_id': 'sid',
  'user': {'id': 'user-1', 'email': 'a@example.com'},
  'is_new_user': isNew,
};

void main() {
  late MemorySessionStore sessions;
  late List<http.Request> requests;
  late FakeClock clock;

  PayRentApi api(http.Response Function(http.Request request) answer) =>
      PayRentApi(
        baseUrl: 'https://api.example.com',
        sessions: sessions,
        schemaVersion: 11,
        appVersion: '0.6.0',
        client: MockClient((request) async {
          requests.add(request);
          return answer(request);
        }),
        clock: clock,
        language: 'uk',
      );

  Session session({String access = 'access-1', DateTime? expires}) => Session(
    accessToken: access,
    accessExpiresAt: expires ?? DateTime.utc(2026, 11, 29, 11),
    refreshToken: 'refresh-1',
    userId: 'user-1',
    email: 'a@example.com',
  );

  setUp(() {
    sessions = MemorySessionStore(session());
    requests = [];
    clock = FakeClock(testNow);
  });

  test('signs in with the emailed code and keeps the session', () async {
    sessions.session = null;
    final client = api((_) => json(authBody(isNew: true)));

    final result = await client.verifyEmail('a@example.com', '123456');

    expect(result.isNewUser, isTrue);
    expect(sessions.session?.accessToken, 'access-2');
    expect(sessions.session?.email, 'a@example.com');
    final request = requests.single;
    expect(
      request.url.toString(),
      'https://api.example.com/v1/auth/email/verify',
    );
    expect(request.headers['Accept-Language'], 'uk');
    expect(jsonDecode(request.body), {
      'email': 'a@example.com',
      'code': '123456',
      'device': {
        'platform': 'android',
        'app_version': '0.6.0',
        'schema_version': 11,
      },
    });
  });

  test("a wrong code is an error with the server's code", () async {
    sessions.session = null;
    final client = api(
      (_) => json({'code': 'invalid_code', 'status': 401}, 401),
    );

    await expectLater(
      client.verifyEmail('a@example.com', '000000'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.code, 'code', 'invalid_code'),
      ),
    );
    expect(sessions.session, isNull);
  });

  test('sync calls carry the token and the versions', () async {
    final client = api((_) => json({'results': <Object>[]}));

    await client.push(const [
      PushChange(table: 'photos', row: {'id': 'x'}, propertyId: 'p1'),
    ]);

    final request = requests.single;
    expect(request.headers['Authorization'], 'Bearer access-1');
    expect(request.headers['X-Schema-Version'], '11');
    expect(request.headers['X-App-Version'], '0.6.0');
    expect(jsonDecode(request.body), {
      'changes': [
        {
          'table': 'photos',
          'property_id': 'p1',
          'row': {'id': 'x'},
        },
      ],
    });
  });

  test('pull sends the cursor and reads the page', () async {
    final client = api(
      (_) => json({
        'changes': [
          {
            'table': 'readings',
            'property_id': 'p1',
            'version': 3,
            'row': {'id': 'r1'},
          },
        ],
        'revoked': ['p2'],
        'cursor': 'next',
        'has_more': true,
      }),
    );

    final page = await client.pull(cursor: 'abc', limit: 50);

    expect(requests.single.url.queryParameters, {
      'cursor': 'abc',
      'limit': '50',
    });
    expect(page.changes.single.version, 3);
    expect(page.revoked, ['p2']);
    expect(page.cursor, 'next');
    expect(page.hasMore, isTrue);
  });

  test('push results are read by status', () async {
    final client = api(
      (_) => json({
        'results': [
          {'table': 'readings', 'status': 'applied', 'version': 4, 'id': 'r1'},
          {
            'table': 'readings',
            'status': 'duplicate',
            'winner_id': 'r2',
            'server_row': {'id': 'r1'},
          },
          {'table': 'x', 'status': 'invalid', 'error': 'unknown_table'},
          {'table': 'x', 'status': 'something-new'},
        ],
      }),
    );

    final results = await client.push(const []);

    expect(
      [for (final r in results) r.status],
      [
        PushStatus.applied,
        PushStatus.duplicate,
        PushStatus.invalid,
        PushStatus.invalid,
      ],
    );
    expect(results[0].version, 4);
    expect(results[1].winnerId, 'r2');
    expect(results[1].serverRow, {'id': 'r1'});
    expect(results[2].error, 'unknown_table');
  });

  test('a rejected token is renewed once and the call repeated', () async {
    var calls = 0;
    final client = api((request) {
      if (request.url.path == '/v1/auth/refresh') return json(authBody());
      return ++calls == 1
          ? json({'code': 'invalid_token'}, 401)
          : json({'results': <Object>[]});
    });

    await client.push(const []);

    expect(requests.map((r) => r.url.path), [
      '/v1/sync/push',
      '/v1/auth/refresh',
      '/v1/sync/push',
    ]);
    expect(requests.last.headers['Authorization'], 'Bearer access-2');
    expect(jsonDecode(requests[1].body), {'refresh_token': 'refresh-1'});
    expect(sessions.session?.refreshToken, 'refresh-2');
    // Name and account stay as they were.
    expect(sessions.session?.email, 'a@example.com');
  });

  test('an access token about to expire is renewed first', () async {
    sessions.session = session(
      expires: testNow.add(const Duration(seconds: 10)),
    );
    final client = api((request) {
      if (request.url.path == '/v1/auth/refresh') return json(authBody());
      return json({'results': <Object>[]});
    });

    await client.push(const []);

    expect(requests.map((r) => r.url.path), [
      '/v1/auth/refresh',
      '/v1/sync/push',
    ]);
  });

  test('simultaneous calls share one renewal', () async {
    sessions.session = session(expires: testNow);
    final client = api((request) {
      if (request.url.path == '/v1/auth/refresh') return json(authBody());
      return json({'results': <Object>[]});
    });

    await Future.wait([client.push(const []), client.push(const [])]);

    expect(
      requests.where((r) => r.url.path == '/v1/auth/refresh'),
      hasLength(1),
    );
  });

  test('a refresh token the server refuses ends the session', () async {
    final client = api((request) {
      if (request.url.path == '/v1/auth/refresh') {
        return json({'code': 'refresh_reused'}, 401);
      }
      return json({'code': 'invalid_token'}, 401);
    });

    await expectLater(client.push(const []), throwsA(isA<SignInRequired>()));
    expect(sessions.session, isNull);
  });

  test('a renewal answered too early keeps the session', () async {
    final client = api((request) {
      if (request.url.path == '/v1/auth/refresh') {
        return json({'code': 'refresh_superseded'}, 401);
      }
      return json({'code': 'invalid_token'}, 401);
    });

    await expectLater(client.push(const []), throwsA(isA<ApiException>()));
    expect(sessions.session, isNotNull);
  });

  test('signed out means no call at all', () async {
    sessions.session = null;
    final client = api((_) => json({}));

    await expectLater(client.pull(), throwsA(isA<SignInRequired>()));
    expect(requests, isEmpty);
  });

  test('no network is told apart from a server error', () async {
    final client = PayRentApi(
      baseUrl: 'https://api.example.com',
      sessions: sessions,
      schemaVersion: 11,
      appVersion: '0.6.0',
      client: MockClient((_) async => throw http.ClientException('offline')),
      clock: clock,
    );

    await expectLater(client.pull(), throwsA(isA<ApiUnreachable>()));
  });

  test('426 means the app is too old', () async {
    final client = api((_) => json({'code': 'upgrade_required'}, 426));

    await expectLater(
      client.pull(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.upgradeRequired,
          'upgradeRequired',
          isTrue,
        ),
      ),
    );
  });

  test('signing out forgets the session even without a network', () async {
    final client = PayRentApi(
      baseUrl: 'https://api.example.com',
      sessions: sessions,
      schemaVersion: 11,
      appVersion: '0.6.0',
      client: MockClient((_) async => throw http.ClientException('offline')),
      clock: clock,
    );

    await client.signOut();

    expect(sessions.session, isNull);
  });
}
