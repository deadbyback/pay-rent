// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this build knows a server (`--dart-define=PAYRENT_API_URL`).
/// Without one the account and sync screens are hidden.

@ProviderFor(syncAvailable)
final syncAvailableProvider = SyncAvailableProvider._();

/// Whether this build knows a server (`--dart-define=PAYRENT_API_URL`).
/// Without one the account and sync screens are hidden.

final class SyncAvailableProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build knows a server (`--dart-define=PAYRENT_API_URL`).
  /// Without one the account and sync screens are hidden.
  SyncAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncAvailableProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncAvailableHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return syncAvailable(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$syncAvailableHash() => r'928ab9e8b9e0af8b2907ee7f99aa25cd7b7b3863';

/// The installed app's version name; the app's bootstrap overrides it.

@ProviderFor(appVersionName)
final appVersionNameProvider = AppVersionNameProvider._();

/// The installed app's version name; the app's bootstrap overrides it.

final class AppVersionNameProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The installed app's version name; the app's bootstrap overrides it.
  AppVersionNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionNameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionNameHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return appVersionName(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$appVersionNameHash() => r'7ba775ca43fd5fd9291ea2d19adedeac6fddc4e8';

/// Changes of the network the phone is on.

@ProviderFor(connectivityChanges)
final connectivityChangesProvider = ConnectivityChangesProvider._();

/// Changes of the network the phone is on.

final class ConnectivityChangesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConnectivityResult>>,
          List<ConnectivityResult>,
          Stream<List<ConnectivityResult>>
        >
    with
        $FutureModifier<List<ConnectivityResult>>,
        $StreamProvider<List<ConnectivityResult>> {
  /// Changes of the network the phone is on.
  ConnectivityChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityChangesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityChangesHash();

  @$internal
  @override
  $StreamProviderElement<List<ConnectivityResult>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ConnectivityResult>> create(Ref ref) {
    return connectivityChanges(ref);
  }
}

String _$connectivityChangesHash() =>
    r'b9cdca0d9d2736e812c2ebf9ca37986ffe9b8d75';

@ProviderFor(sessionStore)
final sessionStoreProvider = SessionStoreProvider._();

final class SessionStoreProvider
    extends $FunctionalProvider<SessionStore, SessionStore, SessionStore>
    with $Provider<SessionStore> {
  SessionStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionStoreHash();

  @$internal
  @override
  $ProviderElement<SessionStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionStore create(Ref ref) {
    return sessionStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionStore>(value),
    );
  }
}

String _$sessionStoreHash() => r'6571f4a3b748147eeb53becd4e3d8eeb3d2c0301';

@ProviderFor(googleIdTokenSource)
final googleIdTokenSourceProvider = GoogleIdTokenSourceProvider._();

final class GoogleIdTokenSourceProvider
    extends
        $FunctionalProvider<
          GoogleIdTokenSource,
          GoogleIdTokenSource,
          GoogleIdTokenSource
        >
    with $Provider<GoogleIdTokenSource> {
  GoogleIdTokenSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleIdTokenSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleIdTokenSourceHash();

  @$internal
  @override
  $ProviderElement<GoogleIdTokenSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GoogleIdTokenSource create(Ref ref) {
    return googleIdTokenSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleIdTokenSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleIdTokenSource>(value),
    );
  }
}

String _$googleIdTokenSourceHash() =>
    r'bd4c2acbee3037a605e3797c9d05be9c19b11282';

@ProviderFor(syncPrefs)
final syncPrefsProvider = SyncPrefsProvider._();

final class SyncPrefsProvider
    extends $FunctionalProvider<SyncPrefs, SyncPrefs, SyncPrefs>
    with $Provider<SyncPrefs> {
  SyncPrefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncPrefsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncPrefsHash();

  @$internal
  @override
  $ProviderElement<SyncPrefs> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncPrefs create(Ref ref) {
    return syncPrefs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncPrefs value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncPrefs>(value),
    );
  }
}

String _$syncPrefsHash() => r'11e101019625c649aae472dc2322ce43b890ae6f';

@ProviderFor(payRentApi)
final payRentApiProvider = PayRentApiProvider._();

final class PayRentApiProvider
    extends $FunctionalProvider<PayRentApi, PayRentApi, PayRentApi>
    with $Provider<PayRentApi> {
  PayRentApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'payRentApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$payRentApiHash();

  @$internal
  @override
  $ProviderElement<PayRentApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PayRentApi create(Ref ref) {
    return payRentApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PayRentApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PayRentApi>(value),
    );
  }
}

String _$payRentApiHash() => r'82011b7b772ac98b80326e540ece50045a0ff178';

@ProviderFor(syncService)
final syncServiceProvider = SyncServiceProvider._();

final class SyncServiceProvider
    extends $FunctionalProvider<SyncService, SyncService, SyncService>
    with $Provider<SyncService> {
  SyncServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncServiceHash();

  @$internal
  @override
  $ProviderElement<SyncService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncService create(Ref ref) {
    return syncService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncService>(value),
    );
  }
}

String _$syncServiceHash() => r'01fda3d4fad69fad1db6d5a2f4d643d1a64c592f';

/// What the sync service is doing, live.

@ProviderFor(syncState)
final syncStateProvider = SyncStateProvider._();

/// What the sync service is doing, live.

final class SyncStateProvider
    extends
        $FunctionalProvider<AsyncValue<SyncState>, SyncState, Stream<SyncState>>
    with $FutureModifier<SyncState>, $StreamProvider<SyncState> {
  /// What the sync service is doing, live.
  SyncStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStateHash();

  @$internal
  @override
  $StreamProviderElement<SyncState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncState> create(Ref ref) {
    return syncState(ref);
  }
}

String _$syncStateHash() => r'e3380faec9da97d7c133ba730321496f6ae13596';

/// How many changes wait to be sent.

@ProviderFor(syncPending)
final syncPendingProvider = SyncPendingProvider._();

/// How many changes wait to be sent.

final class SyncPendingProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// How many changes wait to be sent.
  SyncPendingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncPendingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncPendingHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return syncPending(ref);
  }
}

String _$syncPendingHash() => r'1e8a1fd579fba2c49c0ee1ec2e784e73b6452205';

/// The "synchronize" switch.

@ProviderFor(SyncEnabled)
final syncEnabledProvider = SyncEnabledProvider._();

/// The "synchronize" switch.
final class SyncEnabledProvider extends $NotifierProvider<SyncEnabled, bool> {
  /// The "synchronize" switch.
  SyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncEnabledHash();

  @$internal
  @override
  SyncEnabled create() => SyncEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$syncEnabledHash() => r'cb6145b4176abcaa3cd3995aee9c44d9943600a6';

/// The "synchronize" switch.

abstract class _$SyncEnabled extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The signed-in account: sign-in, sign-out.

@ProviderFor(SyncAccount)
final syncAccountProvider = SyncAccountProvider._();

/// The signed-in account: sign-in, sign-out.
final class SyncAccountProvider
    extends $AsyncNotifierProvider<SyncAccount, Session?> {
  /// The signed-in account: sign-in, sign-out.
  SyncAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncAccountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncAccountHash();

  @$internal
  @override
  SyncAccount create() => SyncAccount();
}

String _$syncAccountHash() => r'd9031d7de310e6b35cae94810ce7cfd6cbde68cf';

/// The signed-in account: sign-in, sign-out.

abstract class _$SyncAccount extends $AsyncNotifier<Session?> {
  FutureOr<Session?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Session?>, Session?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Session?>, Session?>,
              AsyncValue<Session?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
