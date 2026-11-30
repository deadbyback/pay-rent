// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(meterCamera)
final meterCameraProvider = MeterCameraProvider._();

final class MeterCameraProvider
    extends $FunctionalProvider<MeterCamera, MeterCamera, MeterCamera>
    with $Provider<MeterCamera> {
  MeterCameraProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'meterCameraProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$meterCameraHash();

  @$internal
  @override
  $ProviderElement<MeterCamera> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MeterCamera create(Ref ref) {
    return meterCamera(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MeterCamera value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MeterCamera>(value),
    );
  }
}

String _$meterCameraHash() => r'df0c4eb3354d8233568519c25472ab6c032179c2';
