// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meters_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Meters of the current property; empty while there is no property.

@ProviderFor(currentMeters)
final currentMetersProvider = CurrentMetersProvider._();

/// Meters of the current property; empty while there is no property.

final class CurrentMetersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Meter>>,
          List<Meter>,
          Stream<List<Meter>>
        >
    with $FutureModifier<List<Meter>>, $StreamProvider<List<Meter>> {
  /// Meters of the current property; empty while there is no property.
  CurrentMetersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMetersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMetersHash();

  @$internal
  @override
  $StreamProviderElement<List<Meter>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Meter>> create(Ref ref) {
    return currentMeters(ref);
  }
}

String _$currentMetersHash() => r'b46880b7824330bdad7b4e9cee24e82e75063cb4';

/// One meter, or `null` once it is deleted.

@ProviderFor(meter)
final meterProvider = MeterFamily._();

/// One meter, or `null` once it is deleted.

final class MeterProvider
    extends $FunctionalProvider<AsyncValue<Meter?>, Meter?, Stream<Meter?>>
    with $FutureModifier<Meter?>, $StreamProvider<Meter?> {
  /// One meter, or `null` once it is deleted.
  MeterProvider._({
    required MeterFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterHash();

  @override
  String toString() {
    return r'meterProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Meter?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Meter?> create(Ref ref) {
    final argument = this.argument as String;
    return meter(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterHash() => r'3516e0a1d0771805c329c13d27f9d0365806d2e3';

/// One meter, or `null` once it is deleted.

final class MeterFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Meter?>, String> {
  MeterFamily._()
    : super(
        retry: null,
        name: r'meterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One meter, or `null` once it is deleted.

  MeterProvider call(String id) => MeterProvider._(argument: id, from: this);

  @override
  String toString() => r'meterProvider';
}
