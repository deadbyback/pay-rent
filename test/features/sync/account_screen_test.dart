import 'dart:convert';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/sync/data/google_id_token.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';
import 'package:pay_rent/features/sync/domain/sync_state.dart';
import 'package:pay_rent/features/sync/presentation/account_screen.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

import '../../helpers/fakes.dart';
import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';
import 'payrent_api_test.dart' show authBody, json;

class _FakeGoogle implements GoogleIdTokenSource {
  new({this.available = true, this.token = 'google-token'});

  @override
  final bool available;
  final String? token;
  int asked = 0;

  @override
  Future<String?> idToken() async {
    asked++;
    return token;
  }
}

void main() {
  late AppDatabase db;
  late MemorySessionStore sessions;
  late List<http.Request> requests;
  late http.Response Function(http.Request) server;

  http.Response defaultServer(http.Request request) =>
      switch (request.url.path) {
        '/v1/auth/email/start' => http.Response('', 204),
        '/v1/auth/email/verify' || '/v1/auth/google' => json(authBody()),
        '/v1/sync/pull' => json({
          'changes': <Object?>[],
          'revoked': <Object?>[],
          'cursor': 'c1',
          'has_more': false,
        }),
        '/v1/sync/push' => json({'results': <Object?>[]}),
        '/v1/auth/logout' => http.Response('', 204),
        _ => json({'code': 'not_found', 'status': 404}, 404),
      };

  setUp(() {
    db = createTestDatabase();
    sessions = MemorySessionStore();
    requests = [];
    server = defaultServer;
  });

  tearDown(() => db.close());

  Future<ProviderContainer> pumpAccount(
    WidgetTester tester, {
    GoogleIdTokenSource? google,
    List<Override> overrides = const [],
  }) async {
    final prefs = await createTestPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(testNow)),
          sessionStoreProvider.overrideWithValue(sessions),
          googleIdTokenSourceProvider.overrideWithValue(
            google ?? _FakeGoogle(available: false),
          ),
          payRentApiProvider.overrideWith(
            (ref) => PayRentApi(
              baseUrl: 'https://api.example.com',
              sessions: sessions,
              schemaVersion: 11,
              appVersion: '0.6.0',
              clock: FakeClock(testNow),
              client: MockClient((request) async {
                requests.add(request);
                return server(request);
              }),
            ),
          ),
          ...overrides,
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: AccountScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(AccountScreen)),
    );
  }

  testWidgets('signs in with the emailed code and switches sync on', (
    tester,
  ) async {
    final container = await pumpAccount(tester);
    expect(find.byKey(const Key('account.email')), findsOneWidget);
    expect(find.byKey(const Key('account.google')), findsNothing);

    await tester.enterKey('account.email', ' a@example.com ');
    await tester.tapKey('account.sendCode');
    expect(find.text('We sent a 6-digit code to a@example.com'), findsOne);

    await tester.enterKey('account.code', '123456');
    await tester.tapKey('account.verify');

    expect(find.text('Signed in as a@example.com'), findsOneWidget);
    expect(sessions.session?.userId, 'user-1');
    expect(container.read(syncPrefsProvider).enabled, isTrue);
    expect(
      jsonDecode(
        requests.firstWhere((r) => r.url.path.endsWith('/verify')).body,
      ),
      containsPair('code', '123456'),
    );
    // Signing in starts a sync.
    await tester.pumpAndSettle();
    expect(requests.map((r) => r.url.path), contains('/v1/sync/pull'));
  });

  testWidgets('a wrong code says so and keeps the form', (tester) async {
    server = (request) => request.url.path.endsWith('/verify')
        ? json({'code': 'invalid_code', 'status': 401}, 401)
        : defaultServer(request);
    await pumpAccount(tester);

    await tester.enterKey('account.email', 'a@example.com');
    await tester.tapKey('account.sendCode');
    await tester.enterKey('account.code', '000000');
    await tester.tapKey('account.verify');

    expect(find.text('The code is wrong or has expired.'), findsOneWidget);
    expect(find.byKey(const Key('account.code')), findsOneWidget);
    expect(sessions.session, isNull);
  });

  testWidgets('no network is explained', (tester) async {
    server = (_) => throw http.ClientException('offline');
    await pumpAccount(tester);

    await tester.enterKey('account.email', 'a@example.com');
    await tester.tapKey('account.sendCode');

    expect(find.text('No connection. Try again later.'), findsOneWidget);
    expect(find.byKey(const Key('account.code')), findsNothing);
  });

  testWidgets('another email can be chosen after the code was sent', (
    tester,
  ) async {
    await pumpAccount(tester);
    await tester.enterKey('account.email', 'a@example.com');
    await tester.tapKey('account.sendCode');

    await tester.tapKey('account.changeEmail');

    expect(find.byKey(const Key('account.email')), findsOneWidget);
    expect(find.byKey(const Key('account.code')), findsNothing);
  });

  testWidgets('signs in with Google when the build has a client ID', (
    tester,
  ) async {
    final google = _FakeGoogle();
    await pumpAccount(tester, google: google);

    await tester.tapKey('account.google');

    expect(google.asked, 1);
    expect(find.text('Signed in as a@example.com'), findsOneWidget);
    final request = requests.firstWhere((r) => r.url.path == '/v1/auth/google');
    expect(jsonDecode(request.body), containsPair('id_token', 'google-token'));
  });

  testWidgets('closing the Google picker changes nothing', (tester) async {
    await pumpAccount(tester, google: _FakeGoogle(token: null));

    await tester.tapKey('account.google');

    expect(find.byKey(const Key('account.email')), findsOneWidget);
    expect(requests, isEmpty);
  });

  testWidgets('a signed-in phone shows the account, the switch and sign out', (
    tester,
  ) async {
    sessions.session = Session(
      accessToken: 'a',
      accessExpiresAt: DateTime.utc(2030),
      refreshToken: 'r',
      userId: 'user-1',
      email: 'a@example.com',
    );
    final container = await pumpAccount(
      tester,
      overrides: [
        syncStateProvider.overrideWith(
          (ref) => Stream.value(const SyncState()),
        ),
      ],
    );
    expect(find.text('Signed in as a@example.com'), findsOneWidget);
    expect(find.text('Sync is off'), findsOneWidget);

    await tester.tapKey('account.switch');
    expect(container.read(syncPrefsProvider).enabled, isTrue);

    await tester.tapKey('account.signOut');

    expect(find.byKey(const Key('account.email')), findsOneWidget);
    expect(sessions.session, isNull);
    expect(container.read(syncPrefsProvider).enabled, isFalse);
    expect(requests.map((r) => r.url.path), contains('/v1/auth/logout'));
  });
}
