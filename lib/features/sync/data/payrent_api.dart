import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';

/// The server answered with an error (RFC 9457 problem with a `code`).
class ApiException implements Exception {
  const new(this.status, this.code);

  final int status;
  final String code;

  /// The app is too old for the server's database schema.
  bool get upgradeRequired => status == 426;

  @override
  String toString() => 'ApiException($status, $code)';
}

/// No network, or the server did not answer in time.
class ApiUnreachable implements Exception {
  const new(this.cause);

  final Object cause;

  @override
  String toString() => 'ApiUnreachable($cause)';
}

/// The phone is not signed in, or the server ended the session.
class SignInRequired implements Exception {
  const new();

  @override
  String toString() => 'SignInRequired';
}

/// What the server tells about a pushed row.
enum PushStatus {
  applied,
  stale,
  duplicate,
  invalid,
  forbidden;

  static PushStatus parse(String name) => values.firstWhere(
    (s) => s.name == name,
    orElse: () => PushStatus.invalid,
  );
}

class PushResult {
  const new({
    required this.status,
    this.id,
    this.version,
    this.serverRow,
    this.winnerId,
    this.error,
  });

  factory fromJson(Map<String, Object?> json) => PushResult(
    status: PushStatus.parse(json['status']! as String),
    id: json['id'] as String?,
    version: json['version'] as int?,
    serverRow: json['server_row'] as Map<String, Object?>?,
    winnerId: json['winner_id'] as String?,
    error: json['error'] as String?,
  );

  final PushStatus status;
  final String? id;
  final int? version;

  /// The server's version of the row, for `stale` and `duplicate`.
  final Map<String, Object?>? serverRow;
  final String? winnerId;
  final String? error;
}

/// A row to send: the table, its row and, for photos, the property.
class PushChange {
  const new({required this.table, required this.row, this.propertyId});

  final String table;
  final Map<String, Object?> row;
  final String? propertyId;

  Map<String, Object?> toJson() => {
    'table': table,
    if (propertyId != null) 'property_id': propertyId,
    'row': row,
  };
}

/// A row somebody pushed.
class PulledChange {
  const new({
    required this.table,
    required this.propertyId,
    required this.version,
    required this.row,
  });

  factory fromJson(Map<String, Object?> json) => PulledChange(
    table: json['table']! as String,
    propertyId: json['property_id']! as String,
    version: json['version']! as int,
    row: json['row']! as Map<String, Object?>,
  );

  final String table;
  final String propertyId;
  final int version;
  final Map<String, Object?> row;
}

class PullPage {
  const new({
    required this.changes,
    required this.revoked,
    required this.cursor,
    required this.hasMore,
  });

  final List<PulledChange> changes;
  final List<String> revoked;
  final String cursor;
  final bool hasMore;
}

/// What a sign-in returns.
class SignedIn {
  const new({required this.session, required this.isNewUser});

  final Session session;
  final bool isNewUser;
}

/// What the sync service needs from the server.
abstract interface class SyncGateway {
  /// Whether the build knows a server.
  bool get configured;

  /// The signed-in account, or null.
  Future<Session?> currentSession();

  Future<List<PushResult>> push(List<PushChange> changes);

  Future<PullPage> pull({String? cursor, int limit = 500});
}

/// The PayRent server API (`api/openapi.yaml`).
///
/// Signed-in calls carry the access token and, when the server answers 401,
/// get a new token pair once and are sent again. A session the server
/// refuses to renew is dropped and the call fails with [SignInRequired].
class PayRentApi implements SyncGateway {
  new({
    required this.baseUrl,
    required this._sessions,
    required this._schemaVersion,
    required this._appVersion,
    http.Client? client,
    Clock? clock,
    this.language = 'en',
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client(),
       _clock = clock ?? const SystemClock();

  /// The server's address from `--dart-define=PAYRENT_API_URL=...`; empty
  /// in builds without a server.
  static const defaultBaseUrl = String.fromEnvironment('PAYRENT_API_URL');

  /// Android's OAuth *web* client ID the server checks Google ID tokens
  /// against, from `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  final String baseUrl;
  final SessionStore _sessions;
  final int _schemaVersion;
  final String _appVersion;
  final http.Client _client;
  final Clock _clock;
  final Duration timeout;

  /// Language of the emails the server sends: en, uk or ru.
  String language;

  Future<Session?>? _refreshing;

  @override
  bool get configured => baseUrl.isNotEmpty;

  @override
  Future<Session?> currentSession() => _sessions.read();

  Future<void> startEmailSignIn(String email) async {
    await _send('POST', '/v1/auth/email/start', body: {'email': email});
  }

  Future<SignedIn> verifyEmail(String email, String code) =>
      _signIn('/v1/auth/email/verify', {'email': email, 'code': code});

  Future<SignedIn> signInWithGoogle(String idToken) =>
      _signIn('/v1/auth/google', {'id_token': idToken});

  Future<SignedIn> _signIn(String path, Map<String, Object?> body) async {
    final json = await _send(
      'POST',
      path,
      body: {
        ...body,
        'device': {
          'platform': 'android',
          'app_version': _appVersion,
          'schema_version': _schemaVersion,
        },
      },
    );
    final session = _parseSession(json!);
    await _sessions.write(session);
    return SignedIn(session: session, isNewUser: json['is_new_user']! as bool);
  }

  /// Ends this phone's session on the server (if it can be reached) and
  /// forgets it here.
  Future<void> signOut() async {
    try {
      await _send('POST', '/v1/auth/logout', signedIn: true, retryAuth: false);
    } on Object {
      // Offline or already ended: the token is dropped either way.
    }
    await _sessions.clear();
  }

  @override
  Future<List<PushResult>> push(List<PushChange> changes) async {
    final json = await _send(
      'POST',
      '/v1/sync/push',
      body: {
        'changes': [for (final c in changes) c.toJson()],
      },
      signedIn: true,
      sync: true,
    );
    return [
      for (final r in json!['results']! as List<Object?>)
        PushResult.fromJson(r! as Map<String, Object?>),
    ];
  }

  @override
  Future<PullPage> pull({String? cursor, int limit = 500}) async {
    final json = await _send(
      'GET',
      '/v1/sync/pull',
      query: {
        'limit': '$limit',
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
      signedIn: true,
      sync: true,
    );
    return PullPage(
      changes: [
        for (final c in json!['changes']! as List<Object?>)
          PulledChange.fromJson(c! as Map<String, Object?>),
      ],
      revoked: [
        for (final id in json['revoked']! as List<Object?>) id! as String,
      ],
      cursor: json['cursor']! as String,
      hasMore: json['has_more']! as bool,
    );
  }

  Session _parseSession(Map<String, Object?> json, {Session? userFrom}) {
    final user = json['user'] as Map<String, Object?>?;
    return Session(
      accessToken: json['access_token']! as String,
      accessExpiresAt: DateTime.parse(json['access_expires_at']! as String),
      refreshToken: json['refresh_token']! as String,
      userId: user?['id'] as String? ?? userFrom!.userId,
      email: user?['email'] as String? ?? userFrom!.email,
    );
  }

  Future<Map<String, Object?>?> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? query,
    bool signedIn = false,
    bool sync = false,
    bool retryAuth = true,
  }) async {
    Session? session;
    if (signedIn) {
      session = await _freshSession();
    }
    var response = await _request(method, path, body, query, session, sync);
    if (signedIn && response.statusCode == 401 && retryAuth) {
      final renewed = await _refresh(session);
      response = await _request(method, path, body, query, renewed, sync);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body) as Map<String, Object?>;
    }
    throw ApiException(response.statusCode, _problemCode(response));
  }

  String _problemCode(http.Response response) {
    try {
      final json = jsonDecode(response.body);
      if (json is Map<String, Object?> && json['code'] is String) {
        return json['code']! as String;
      }
    } on FormatException {
      // Not a problem document: a proxy's error page, say.
    }
    return 'unknown';
  }

  Future<http.Response> _request(
    String method,
    String path,
    Map<String, Object?>? body,
    Map<String, String>? query,
    Session? session,
    bool sync,
  ) async {
    final uri = Uri.parse(baseUrl).replace(path: path, queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json'
      ..headers['Accept-Language'] = language;
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }
    if (session != null) {
      request.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    if (sync) {
      request.headers['X-Schema-Version'] = '$_schemaVersion';
      request.headers['X-App-Version'] = _appVersion;
    }
    try {
      final streamed = await _client.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on Exception catch (e) {
      throw ApiUnreachable(e);
    }
  }

  /// The stored session with an access token that lasts a little longer.
  Future<Session> _freshSession() async {
    final session = await _sessions.read();
    if (session == null) throw const SignInRequired();
    final soon = _clock.now().add(const Duration(seconds: 30));
    if (session.accessExpiresAt.isAfter(soon)) return session;
    return await _refresh(session) ?? (throw const SignInRequired());
  }

  /// One refresh at a time: the server retires the old refresh token with
  /// every use.
  Future<Session?> _refresh(Session? used) =>
      _refreshing ??= _doRefresh(used).whenComplete(() => _refreshing = null);

  Future<Session?> _doRefresh(Session? used) async {
    // Another call may have refreshed while this one waited.
    final stored = await _sessions.read();
    if (stored == null) throw const SignInRequired();
    if (used != null && stored.refreshToken != used.refreshToken) {
      return stored;
    }
    final response = await _request(
      'POST',
      '/v1/auth/refresh',
      {'refresh_token': stored.refreshToken},
      null,
      null,
      false,
    );
    if (response.statusCode == 200) {
      final renewed = _parseSession(
        jsonDecode(response.body) as Map<String, Object?>,
        userFrom: stored,
      );
      await _sessions.write(renewed);
      return renewed;
    }
    final code = _problemCode(response);
    if (response.statusCode == 401 && code != 'refresh_superseded') {
      // Expired, revoked or leaked: signing in again is the only way.
      await _sessions.clear();
      throw const SignInRequired();
    }
    throw ApiException(response.statusCode, code);
  }

  void close() => _client.close();
}
