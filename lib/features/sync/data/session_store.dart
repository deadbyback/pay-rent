import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The account the phone is signed in to and its tokens.
class Session {
  const new({
    required this.accessToken,
    required this.accessExpiresAt,
    required this.refreshToken,
    required this.userId,
    required this.email,
  });

  factory fromJson(Map<String, Object?> json) => Session(
    accessToken: json['access_token']! as String,
    accessExpiresAt: DateTime.parse(json['access_expires_at']! as String),
    refreshToken: json['refresh_token']! as String,
    userId: json['user_id']! as String,
    email: json['email']! as String,
  );

  final String accessToken;
  final DateTime accessExpiresAt;
  final String refreshToken;
  final String userId;
  final String email;

  Session withTokens({
    required String accessToken,
    required DateTime accessExpiresAt,
    required String refreshToken,
  }) => Session(
    accessToken: accessToken,
    accessExpiresAt: accessExpiresAt,
    refreshToken: refreshToken,
    userId: userId,
    email: email,
  );

  Map<String, Object?> toJson() => {
    'access_token': accessToken,
    'access_expires_at': accessExpiresAt.toUtc().toIso8601String(),
    'refresh_token': refreshToken,
    'user_id': userId,
    'email': email,
  };
}

/// Where the session lives between runs.
abstract interface class SessionStore {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}

/// Keeps the session in the Android Keystore-backed secure storage.
///
/// A session that cannot be read (the data came back from a backup onto a
/// phone with other keys, or is damaged) counts as signed out.
class SecureSessionStore implements SessionStore {
  const new([this._storage = const FlutterSecureStorage()]);

  static const _key = 'payrent.session';

  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    try {
      final text = await _storage.read(key: _key);
      if (text == null) return null;
      return Session.fromJson(jsonDecode(text) as Map<String, Object?>);
    } on Object {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Object {
      // Nothing to remove, or storage that cannot be opened: both mean
      // there is no session to keep.
    }
  }
}

/// A session held in memory, for tests.
class MemorySessionStore implements SessionStore {
  new([this.session]);

  Session? session;

  @override
  Future<Session?> read() async => session;

  @override
  Future<void> write(Session session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}
