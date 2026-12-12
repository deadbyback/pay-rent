// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onnx_drum_nets.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The drum model's pipeline, null when the model isn't on the phone (or
/// can't be opened).

@ProviderFor(drumPipeline)
final drumPipelineProvider = DrumPipelineProvider._();

/// The drum model's pipeline, null when the model isn't on the phone (or
/// can't be opened).

final class DrumPipelineProvider
    extends
        $FunctionalProvider<
          AsyncValue<DrumPipeline?>,
          DrumPipeline?,
          FutureOr<DrumPipeline?>
        >
    with $FutureModifier<DrumPipeline?>, $FutureProvider<DrumPipeline?> {
  /// The drum model's pipeline, null when the model isn't on the phone (or
  /// can't be opened).
  DrumPipelineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'drumPipelineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$drumPipelineHash();

  @$internal
  @override
  $FutureProviderElement<DrumPipeline?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DrumPipeline?> create(Ref ref) {
    return drumPipeline(ref);
  }
}

String _$drumPipelineHash() => r'90dd58fd231c7f015662da747e4c95115a69c6d0';
