// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'readings_use_cases.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(replaceMeter)
final replaceMeterProvider = ReplaceMeterProvider._();

final class ReplaceMeterProvider
    extends $FunctionalProvider<ReplaceMeter, ReplaceMeter, ReplaceMeter>
    with $Provider<ReplaceMeter> {
  ReplaceMeterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'replaceMeterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$replaceMeterHash();

  @$internal
  @override
  $ProviderElement<ReplaceMeter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReplaceMeter create(Ref ref) {
    return replaceMeter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReplaceMeter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReplaceMeter>(value),
    );
  }
}

String _$replaceMeterHash() => r'9aecb67e20aaff3b6f0f6f9d1b068df5dff891c1';
