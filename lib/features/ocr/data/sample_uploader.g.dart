// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sample_uploader.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sampleUploader)
final sampleUploaderProvider = SampleUploaderProvider._();

final class SampleUploaderProvider
    extends $FunctionalProvider<SampleUploader, SampleUploader, SampleUploader>
    with $Provider<SampleUploader> {
  SampleUploaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sampleUploaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sampleUploaderHash();

  @$internal
  @override
  $ProviderElement<SampleUploader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SampleUploader create(Ref ref) {
    return sampleUploader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SampleUploader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SampleUploader>(value),
    );
  }
}

String _$sampleUploaderHash() => r'a242532065266648a421122022693a24dc843973';
