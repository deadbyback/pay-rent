// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experiment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this build has the new design. Override with `false` to ship a
/// build with the classic design only: the test then can't start and the
/// switch in More is hidden.

@ProviderFor(newDesignAvailable)
final newDesignAvailableProvider = NewDesignAvailableProvider._();

/// Whether this build has the new design. Override with `false` to ship a
/// build with the classic design only: the test then can't start and the
/// switch in More is hidden.

final class NewDesignAvailableProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build has the new design. Override with `false` to ship a
  /// build with the classic design only: the test then can't start and the
  /// switch in More is hidden.
  NewDesignAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newDesignAvailableProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newDesignAvailableHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return newDesignAvailable(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$newDesignAvailableHash() =>
    r'7f1f5ab14012fb6bce8d4c5008839276ffac0e2b';

@ProviderFor(experimentStore)
final experimentStoreProvider = ExperimentStoreProvider._();

final class ExperimentStoreProvider
    extends
        $FunctionalProvider<ExperimentStore, ExperimentStore, ExperimentStore>
    with $Provider<ExperimentStore> {
  ExperimentStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'experimentStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$experimentStoreHash();

  @$internal
  @override
  $ProviderElement<ExperimentStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExperimentStore create(Ref ref) {
    return experimentStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExperimentStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExperimentStore>(value),
    );
  }
}

String _$experimentStoreHash() => r'c2e4162abd4a4683b2a443c25ba27b22d842ba96';

@ProviderFor(experimentConfigSource)
final experimentConfigSourceProvider = ExperimentConfigSourceProvider._();

final class ExperimentConfigSourceProvider
    extends
        $FunctionalProvider<
          ExperimentConfigSource,
          ExperimentConfigSource,
          ExperimentConfigSource
        >
    with $Provider<ExperimentConfigSource> {
  ExperimentConfigSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'experimentConfigSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$experimentConfigSourceHash();

  @$internal
  @override
  $ProviderElement<ExperimentConfigSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExperimentConfigSource create(Ref ref) {
    return experimentConfigSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExperimentConfigSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExperimentConfigSource>(value),
    );
  }
}

String _$experimentConfigSourceHash() =>
    r'5b89d13627ec27e33f84faebe5f951ff484a17b8';

/// The remote config: the cached one at once, refreshed by [refresh].

@ProviderFor(ExperimentConfigController)
final experimentConfigControllerProvider =
    ExperimentConfigControllerProvider._();

/// The remote config: the cached one at once, refreshed by [refresh].
final class ExperimentConfigControllerProvider
    extends $NotifierProvider<ExperimentConfigController, ExperimentConfig> {
  /// The remote config: the cached one at once, refreshed by [refresh].
  ExperimentConfigControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'experimentConfigControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$experimentConfigControllerHash();

  @$internal
  @override
  ExperimentConfigController create() => ExperimentConfigController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExperimentConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExperimentConfig>(value),
    );
  }
}

String _$experimentConfigControllerHash() =>
    r'7c5b1144b54572d76ea0acf1a03d7a75fa9c3a53';

/// The remote config: the cached one at once, refreshed by [refresh].

abstract class _$ExperimentConfigController
    extends $Notifier<ExperimentConfig> {
  ExperimentConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExperimentConfig, ExperimentConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExperimentConfig, ExperimentConfig>,
              ExperimentConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The design in effect and the tester's place in the test.

@ProviderFor(DesignController)
final designControllerProvider = DesignControllerProvider._();

/// The design in effect and the tester's place in the test.
final class DesignControllerProvider
    extends $NotifierProvider<DesignController, DesignState> {
  /// The design in effect and the tester's place in the test.
  DesignControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'designControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$designControllerHash();

  @$internal
  @override
  DesignController create() => DesignController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DesignState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DesignState>(value),
    );
  }
}

String _$designControllerHash() => r'46f1fa22094c31db40a5b24bee193a1c136738b6';

/// The design in effect and the tester's place in the test.

abstract class _$DesignController extends $Notifier<DesignState> {
  DesignState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DesignState, DesignState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DesignState, DesignState>,
              DesignState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether this build can send reports at all (it has a Sentry key).

@ProviderFor(crashReporterConfigured)
final crashReporterConfiguredProvider = CrashReporterConfiguredProvider._();

/// Whether this build can send reports at all (it has a Sentry key).

final class CrashReporterConfiguredProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build can send reports at all (it has a Sentry key).
  CrashReporterConfiguredProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'crashReporterConfiguredProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashReporterConfiguredHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return crashReporterConfigured(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$crashReporterConfiguredHash() =>
    r'2b912015a84120c733c9da3e41fff0a66192c31b';

/// Whether usage numbers can be sent at all: the build has a Sentry key and
/// crash reports are on.

@ProviderFor(usageStatsPossible)
final usageStatsPossibleProvider = UsageStatsPossibleProvider._();

/// Whether usage numbers can be sent at all: the build has a Sentry key and
/// crash reports are on.

final class UsageStatsPossibleProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether usage numbers can be sent at all: the build has a Sentry key and
  /// crash reports are on.
  UsageStatsPossibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usageStatsPossibleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usageStatsPossibleHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return usageStatsPossible(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$usageStatsPossibleHash() =>
    r'd3de749cf08aaeca71e2c12d585f09746d8c533c';

/// The "Help compare designs" switch. Off until the user agrees.

@ProviderFor(UsageStatsEnabled)
final usageStatsEnabledProvider = UsageStatsEnabledProvider._();

/// The "Help compare designs" switch. Off until the user agrees.
final class UsageStatsEnabledProvider
    extends $NotifierProvider<UsageStatsEnabled, bool> {
  /// The "Help compare designs" switch. Off until the user agrees.
  UsageStatsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usageStatsEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usageStatsEnabledHash();

  @$internal
  @override
  UsageStatsEnabled create() => UsageStatsEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$usageStatsEnabledHash() => r'99c53591313ff746b5adb6112dc8bac2913da73c';

/// The "Help compare designs" switch. Off until the user agrees.

abstract class _$UsageStatsEnabled extends $Notifier<bool> {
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

@ProviderFor(usageMetrics)
final usageMetricsProvider = UsageMetricsProvider._();

final class UsageMetricsProvider
    extends $FunctionalProvider<UsageMetrics, UsageMetrics, UsageMetrics>
    with $Provider<UsageMetrics> {
  UsageMetricsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usageMetricsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usageMetricsHash();

  @$internal
  @override
  $ProviderElement<UsageMetrics> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UsageMetrics create(Ref ref) {
    return usageMetrics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UsageMetrics value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UsageMetrics>(value),
    );
  }
}

String _$usageMetricsHash() => r'c9fdb5877fba5f19610726e6cded169468e2ee52';

@ProviderFor(designMetrics)
final designMetricsProvider = DesignMetricsProvider._();

final class DesignMetricsProvider
    extends $FunctionalProvider<DesignMetrics, DesignMetrics, DesignMetrics>
    with $Provider<DesignMetrics> {
  DesignMetricsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'designMetricsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$designMetricsHash();

  @$internal
  @override
  $ProviderElement<DesignMetrics> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DesignMetrics create(Ref ref) {
    return designMetrics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DesignMetrics value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DesignMetrics>(value),
    );
  }
}

String _$designMetricsHash() => r'78aa6d3c21a6e650da20e3ebf15a1660b15b8eb2';
