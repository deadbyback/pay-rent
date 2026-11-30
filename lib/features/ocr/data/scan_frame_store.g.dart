// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_frame_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(scanFrameStore)
final scanFrameStoreProvider = ScanFrameStoreProvider._();

final class ScanFrameStoreProvider
    extends $FunctionalProvider<ScanFrameStore, ScanFrameStore, ScanFrameStore>
    with $Provider<ScanFrameStore> {
  ScanFrameStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scanFrameStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scanFrameStoreHash();

  @$internal
  @override
  $ProviderElement<ScanFrameStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScanFrameStore create(Ref ref) {
    return scanFrameStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScanFrameStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScanFrameStore>(value),
    );
  }
}

String _$scanFrameStoreHash() => r'523aaa45c507f3e5afd7acd9a9e2e3f6679319db';
