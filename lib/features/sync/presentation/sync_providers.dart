import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/features/sync/data/google_id_token.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';
import 'package:pay_rent/features/sync/data/sync_prefs.dart';
import 'package:pay_rent/features/sync/data/sync_service.dart';
import 'package:pay_rent/features/sync/domain/sync_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_providers.g.dart';

/// Whether this build knows a server (`--dart-define=PAYRENT_API_URL`).
/// Without one the account and sync screens are hidden.
@Riverpod(keepAlive: true)
bool syncAvailable(Ref ref) => PayRentApi.defaultBaseUrl.isNotEmpty;

/// The installed app's version name; the app's bootstrap overrides it.
@Riverpod(keepAlive: true)
String appVersionName(Ref ref) => '0.0.0';

/// Changes of the network the phone is on.
@Riverpod(keepAlive: true)
Stream<List<ConnectivityResult>> connectivityChanges(Ref ref) =>
    Connectivity().onConnectivityChanged;

@Riverpod(keepAlive: true)
SessionStore sessionStore(Ref ref) => const SecureSessionStore();

@Riverpod(keepAlive: true)
GoogleIdTokenSource googleIdTokenSource(Ref ref) => GoogleSignInSource();

@Riverpod(keepAlive: true)
SyncPrefs syncPrefs(Ref ref) => SyncPrefs(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
PayRentApi payRentApi(Ref ref) {
  final api = PayRentApi(
    baseUrl: PayRentApi.defaultBaseUrl,
    sessions: ref.watch(sessionStoreProvider),
    schemaVersion: ref.watch(appDatabaseProvider).schemaVersion,
    appVersion: ref.watch(appVersionNameProvider),
    language: _emailLanguage(ref.read(languageControllerProvider)?.code),
  );
  ref
    // The server writes its emails in the app's language.
    ..listen(languageControllerProvider, (_, language) {
      api.language = _emailLanguage(language?.code);
    })
    ..onDispose(api.close);
  return api;
}

String _emailLanguage(String? code) {
  final language =
      code ?? PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  return const {'en', 'uk', 'ru'}.contains(language) ? language : 'en';
}

@Riverpod(keepAlive: true)
SyncService syncService(Ref ref) {
  final service = SyncService(
    db: ref.watch(appDatabaseProvider),
    api: ref.watch(payRentApiProvider),
    prefs: ref.watch(syncPrefsProvider),
    clock: ref.watch(clockProvider),
    onError: (error, stack) => FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'sync'),
    ),
  );
  ref.onDispose(service.dispose);
  return service;
}

/// What the sync service is doing, live.
@Riverpod(keepAlive: true)
Stream<SyncState> syncState(Ref ref) async* {
  final service = ref.watch(syncServiceProvider);
  yield service.state;
  yield* service.states;
}

/// How many changes wait to be sent.
@riverpod
Stream<int> syncPending(Ref ref) async* {
  final service = ref.watch(syncServiceProvider);
  final db = ref.watch(appDatabaseProvider);
  final updates = db.tableUpdates(TableUpdateQuery.onTable(db.syncOutbox));
  yield await service.pending();
  await for (final _ in updates) {
    yield await service.pending();
  }
}

/// The "synchronize" switch.
@Riverpod(keepAlive: true)
class SyncEnabled extends _$SyncEnabled {
  @override
  bool build() => ref.watch(syncPrefsProvider).enabled;

  Future<void> set({required bool enabled}) async {
    state = enabled;
    await ref.read(syncPrefsProvider).setEnabled(on: enabled);
    unawaited(ref.read(syncServiceProvider).sync());
  }
}

/// The signed-in account: sign-in, sign-out.
@Riverpod(keepAlive: true)
class SyncAccount extends _$SyncAccount {
  @override
  Future<Session?> build() {
    // A session the server ended is gone from the store; look again.
    ref.listen(syncStateProvider, (_, next) {
      if (next.value?.problem == SyncProblem.signInRequired) {
        ref.invalidateSelf();
      }
    });
    return ref.watch(payRentApiProvider).currentSession();
  }

  Future<void> startEmail(String email) =>
      ref.read(payRentApiProvider).startEmailSignIn(email);

  Future<void> verifyEmail(String email, String code) async {
    final api = ref.read(payRentApiProvider);
    final signedIn = await api.verifyEmail(email, code);
    await _signedIn(signedIn.session);
  }

  /// Returns false when the user closed the account picker.
  Future<bool> signInWithGoogle() async {
    final token = await ref.read(googleIdTokenSourceProvider).idToken();
    if (token == null) return false;
    final signedIn = await ref.read(payRentApiProvider).signInWithGoogle(token);
    await _signedIn(signedIn.session);
    return true;
  }

  Future<void> _signedIn(Session session) async {
    state = AsyncData(session);
    // Signing in is asking for sync.
    await ref.read(syncEnabledProvider.notifier).set(enabled: true);
  }

  Future<void> signOut() async {
    await ref.read(payRentApiProvider).signOut();
    state = const AsyncData(null);
    await ref.read(syncEnabledProvider.notifier).set(enabled: false);
  }
}
