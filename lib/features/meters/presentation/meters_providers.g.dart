// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meters_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Meters of the current property, including replaced ones; empty while
/// there is no property.

@ProviderFor(allMeters)
final allMetersProvider = AllMetersProvider._();

/// Meters of the current property, including replaced ones; empty while
/// there is no property.

final class AllMetersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Meter>>,
          List<Meter>,
          Stream<List<Meter>>
        >
    with $FutureModifier<List<Meter>>, $StreamProvider<List<Meter>> {
  /// Meters of the current property, including replaced ones; empty while
  /// there is no property.
  AllMetersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allMetersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allMetersHash();

  @$internal
  @override
  $StreamProviderElement<List<Meter>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Meter>> create(Ref ref) {
    return allMeters(ref);
  }
}

String _$allMetersHash() => r'aff79c4dfb7b700815328a4b94c925af8b822f62';

/// Meters in service: replaced meters are left out.

@ProviderFor(currentMeters)
final currentMetersProvider = CurrentMetersProvider._();

/// Meters in service: replaced meters are left out.

final class CurrentMetersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Meter>>,
          List<Meter>,
          FutureOr<List<Meter>>
        >
    with $FutureModifier<List<Meter>>, $FutureProvider<List<Meter>> {
  /// Meters in service: replaced meters are left out.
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
  $FutureProviderElement<List<Meter>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Meter>> create(Ref ref) {
    return currentMeters(ref);
  }
}

String _$currentMetersHash() => r'0ee45a3e847ce0790619f272f3703b4f30a47614';

/// The meter that [meterId] replaced, if any.

@ProviderFor(replacedMeter)
final replacedMeterProvider = ReplacedMeterFamily._();

/// The meter that [meterId] replaced, if any.

final class ReplacedMeterProvider
    extends $FunctionalProvider<AsyncValue<Meter?>, Meter?, FutureOr<Meter?>>
    with $FutureModifier<Meter?>, $FutureProvider<Meter?> {
  /// The meter that [meterId] replaced, if any.
  ReplacedMeterProvider._({
    required ReplacedMeterFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'replacedMeterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$replacedMeterHash();

  @override
  String toString() {
    return r'replacedMeterProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Meter?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Meter?> create(Ref ref) {
    final argument = this.argument as String;
    return replacedMeter(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReplacedMeterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$replacedMeterHash() => r'823690349fd8925bcac437953a698c0564147e9f';

/// The meter that [meterId] replaced, if any.

final class ReplacedMeterFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Meter?>, String> {
  ReplacedMeterFamily._()
    : super(
        retry: null,
        name: r'replacedMeterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The meter that [meterId] replaced, if any.

  ReplacedMeterProvider call(String meterId) =>
      ReplacedMeterProvider._(argument: meterId, from: this);

  @override
  String toString() => r'replacedMeterProvider';
}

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
