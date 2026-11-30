// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(crashReporter)
final crashReporterProvider = CrashReporterProvider._();

final class CrashReporterProvider
    extends $FunctionalProvider<CrashReporter, CrashReporter, CrashReporter>
    with $Provider<CrashReporter> {
  CrashReporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'crashReporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashReporterHash();

  @$internal
  @override
  $ProviderElement<CrashReporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CrashReporter create(Ref ref) {
    return crashReporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CrashReporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CrashReporter>(value),
    );
  }
}

String _$crashReporterHash() => r'9e140b220b069e18c5e80e9ca36cd73e071bfeb8';

/// The "Send crash reports" switch; applies at once.

@ProviderFor(CrashReportsEnabled)
final crashReportsEnabledProvider = CrashReportsEnabledProvider._();

/// The "Send crash reports" switch; applies at once.
final class CrashReportsEnabledProvider
    extends $NotifierProvider<CrashReportsEnabled, bool> {
  /// The "Send crash reports" switch; applies at once.
  CrashReportsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'crashReportsEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashReportsEnabledHash();

  @$internal
  @override
  CrashReportsEnabled create() => CrashReportsEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$crashReportsEnabledHash() =>
    r'139904cfd5214002bdd964f4ccc5cd23fd23f75d';

/// The "Send crash reports" switch; applies at once.

abstract class _$CrashReportsEnabled extends $Notifier<bool> {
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

@ProviderFor(feedbackSender)
final feedbackSenderProvider = FeedbackSenderProvider._();

final class FeedbackSenderProvider
    extends $FunctionalProvider<FeedbackSender, FeedbackSender, FeedbackSender>
    with $Provider<FeedbackSender> {
  FeedbackSenderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'feedbackSenderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$feedbackSenderHash();

  @$internal
  @override
  $ProviderElement<FeedbackSender> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FeedbackSender create(Ref ref) {
    return feedbackSender(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackSender value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackSender>(value),
    );
  }
}

String _$feedbackSenderHash() => r'3024550406b7ad22d643f434f0a3be0b7588ce2f';
