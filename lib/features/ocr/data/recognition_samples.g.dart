// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognition_samples.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recognitionSamples)
final recognitionSamplesProvider = RecognitionSamplesProvider._();

final class RecognitionSamplesProvider
    extends
        $FunctionalProvider<
          RecognitionSamples,
          RecognitionSamples,
          RecognitionSamples
        >
    with $Provider<RecognitionSamples> {
  RecognitionSamplesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recognitionSamplesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recognitionSamplesHash();

  @$internal
  @override
  $ProviderElement<RecognitionSamples> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecognitionSamples create(Ref ref) {
    return recognitionSamples(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecognitionSamples value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecognitionSamples>(value),
    );
  }
}

String _$recognitionSamplesHash() =>
    r'59f6171861ae7dd71e559d83b858e80db0e4daed';
