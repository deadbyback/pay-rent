// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meter_text_recognizer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(meterTextRecognizer)
final meterTextRecognizerProvider = MeterTextRecognizerProvider._();

final class MeterTextRecognizerProvider
    extends
        $FunctionalProvider<
          MeterTextRecognizer,
          MeterTextRecognizer,
          MeterTextRecognizer
        >
    with $Provider<MeterTextRecognizer> {
  MeterTextRecognizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'meterTextRecognizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$meterTextRecognizerHash();

  @$internal
  @override
  $ProviderElement<MeterTextRecognizer> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MeterTextRecognizer create(Ref ref) {
    return meterTextRecognizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MeterTextRecognizer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MeterTextRecognizer>(value),
    );
  }
}

String _$meterTextRecognizerHash() =>
    r'755094babeb06b33f9b77477d78d3e04c5cb7d46';
