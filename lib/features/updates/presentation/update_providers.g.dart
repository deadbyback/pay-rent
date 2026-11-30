// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this build looks for new versions on GitHub Releases.
///
/// Only the APK that the Release workflow publishes there turns it on
/// (`--dart-define=PAYRENT_GITHUB_UPDATES=true`). Debug builds and builds
/// for Google Play, which updates apps itself, leave it off.

@ProviderFor(updateChecksSupported)
final updateChecksSupportedProvider = UpdateChecksSupportedProvider._();

/// Whether this build looks for new versions on GitHub Releases.
///
/// Only the APK that the Release workflow publishes there turns it on
/// (`--dart-define=PAYRENT_GITHUB_UPDATES=true`). Debug builds and builds
/// for Google Play, which updates apps itself, leave it off.

final class UpdateChecksSupportedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build looks for new versions on GitHub Releases.
  ///
  /// Only the APK that the Release workflow publishes there turns it on
  /// (`--dart-define=PAYRENT_GITHUB_UPDATES=true`). Debug builds and builds
  /// for Google Play, which updates apps itself, leave it off.
  UpdateChecksSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateChecksSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateChecksSupportedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return updateChecksSupported(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$updateChecksSupportedHash() =>
    r'5e4550b317456d790b3fd738734711104e17ddf8';

/// The installed version, from the platform.

@ProviderFor(installedVersion)
final installedVersionProvider = InstalledVersionProvider._();

/// The installed version, from the platform.

final class InstalledVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppVersion>,
          AppVersion,
          FutureOr<AppVersion>
        >
    with $FutureModifier<AppVersion>, $FutureProvider<AppVersion> {
  /// The installed version, from the platform.
  InstalledVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedVersionHash();

  @$internal
  @override
  $FutureProviderElement<AppVersion> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AppVersion> create(Ref ref) {
    return installedVersion(ref);
  }
}

String _$installedVersionHash() => r'98f752b54de083968dd4dcfd1ddd56c0523cc86d';

@ProviderFor(updateSource)
final updateSourceProvider = UpdateSourceProvider._();

final class UpdateSourceProvider
    extends $FunctionalProvider<UpdateSource, UpdateSource, UpdateSource>
    with $Provider<UpdateSource> {
  UpdateSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateSourceHash();

  @$internal
  @override
  $ProviderElement<UpdateSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateSource create(Ref ref) {
    return updateSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateSource>(value),
    );
  }
}

String _$updateSourceHash() => r'18bf3683308091f57d84d171243a21614fb61eb9';

@ProviderFor(updateCheckStore)
final updateCheckStoreProvider = UpdateCheckStoreProvider._();

final class UpdateCheckStoreProvider
    extends
        $FunctionalProvider<
          UpdateCheckStore,
          UpdateCheckStore,
          UpdateCheckStore
        >
    with $Provider<UpdateCheckStore> {
  UpdateCheckStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCheckStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCheckStoreHash();

  @$internal
  @override
  $ProviderElement<UpdateCheckStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateCheckStore create(Ref ref) {
    return updateCheckStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateCheckStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateCheckStore>(value),
    );
  }
}

String _$updateCheckStoreHash() => r'870e42b93e7d1e71851763898abc6896ffefd65d';

/// The user's "Check for updates" switch.

@ProviderFor(UpdateChecksEnabled)
final updateChecksEnabledProvider = UpdateChecksEnabledProvider._();

/// The user's "Check for updates" switch.
final class UpdateChecksEnabledProvider
    extends $NotifierProvider<UpdateChecksEnabled, bool> {
  /// The user's "Check for updates" switch.
  UpdateChecksEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateChecksEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateChecksEnabledHash();

  @$internal
  @override
  UpdateChecksEnabled create() => UpdateChecksEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$updateChecksEnabledHash() =>
    r'3a313b023c18c5d18b5a9e73c6c4040c08578499';

/// The user's "Check for updates" switch.

abstract class _$UpdateChecksEnabled extends $Notifier<bool> {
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

/// A release newer than the installed version; `null` when there is none,
/// checks are off or GitHub can't be reached and nothing was found before.

@ProviderFor(availableUpdate)
final availableUpdateProvider = AvailableUpdateProvider._();

/// A release newer than the installed version; `null` when there is none,
/// checks are off or GitHub can't be reached and nothing was found before.

final class AvailableUpdateProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppUpdate?>,
          AppUpdate?,
          FutureOr<AppUpdate?>
        >
    with $FutureModifier<AppUpdate?>, $FutureProvider<AppUpdate?> {
  /// A release newer than the installed version; `null` when there is none,
  /// checks are off or GitHub can't be reached and nothing was found before.
  AvailableUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableUpdateHash();

  @$internal
  @override
  $FutureProviderElement<AppUpdate?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AppUpdate?> create(Ref ref) {
    return availableUpdate(ref);
  }
}

String _$availableUpdateHash() => r'138da65eb6833ff5cf11cd88de1c7ec9d9a3d129';
