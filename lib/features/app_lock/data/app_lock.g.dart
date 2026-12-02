// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceAuth)
final deviceAuthProvider = DeviceAuthProvider._();

final class DeviceAuthProvider
    extends $FunctionalProvider<DeviceAuth, DeviceAuth, DeviceAuth>
    with $Provider<DeviceAuth> {
  DeviceAuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceAuthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceAuthHash();

  @$internal
  @override
  $ProviderElement<DeviceAuth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceAuth create(Ref ref) {
    return deviceAuth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceAuth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceAuth>(value),
    );
  }
}

String _$deviceAuthHash() => r'9e5857d434ce5f0c24de717c13f182385c306499';

@ProviderFor(appLockStore)
final appLockStoreProvider = AppLockStoreProvider._();

final class AppLockStoreProvider
    extends $FunctionalProvider<AppLockStore, AppLockStore, AppLockStore>
    with $Provider<AppLockStore> {
  AppLockStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockStoreHash();

  @$internal
  @override
  $ProviderElement<AppLockStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLockStore create(Ref ref) {
    return appLockStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLockStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLockStore>(value),
    );
  }
}

String _$appLockStoreHash() => r'8e9b0a7f17e36c9e79f98898a696212894257bf9';

/// The lock setting, for the More tab and the lock gate.

@ProviderFor(AppLockEnabled)
final appLockEnabledProvider = AppLockEnabledProvider._();

/// The lock setting, for the More tab and the lock gate.
final class AppLockEnabledProvider
    extends $NotifierProvider<AppLockEnabled, bool> {
  /// The lock setting, for the More tab and the lock gate.
  AppLockEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockEnabledHash();

  @$internal
  @override
  AppLockEnabled create() => AppLockEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$appLockEnabledHash() => r'b58202ad571cb3c2eb27e628fbbae8c74a28de1e';

/// The lock setting, for the More tab and the lock gate.

abstract class _$AppLockEnabled extends $Notifier<bool> {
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
