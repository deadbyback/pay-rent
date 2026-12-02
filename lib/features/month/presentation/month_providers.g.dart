// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The meter round of the month [periodKey] for the current property.

@ProviderFor(meterRoundOf)
final meterRoundOfProvider = MeterRoundOfFamily._();

/// The meter round of the month [periodKey] for the current property.

final class MeterRoundOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<MeterRound>,
          MeterRound,
          FutureOr<MeterRound>
        >
    with $FutureModifier<MeterRound>, $FutureProvider<MeterRound> {
  /// The meter round of the month [periodKey] for the current property.
  MeterRoundOfProvider._({
    required MeterRoundOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterRoundOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterRoundOfHash();

  @override
  String toString() {
    return r'meterRoundOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MeterRound> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MeterRound> create(Ref ref) {
    final argument = this.argument as String;
    return meterRoundOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterRoundOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterRoundOfHash() => r'effeeb8b81bea6e3f7ee66085974933485aef523';

/// The meter round of the month [periodKey] for the current property.

final class MeterRoundOfFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MeterRound>, String> {
  MeterRoundOfFamily._()
    : super(
        retry: null,
        name: r'meterRoundOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The meter round of the month [periodKey] for the current property.

  MeterRoundOfProvider call(String periodKey) =>
      MeterRoundOfProvider._(argument: periodKey, from: this);

  @override
  String toString() => r'meterRoundOfProvider';
}
