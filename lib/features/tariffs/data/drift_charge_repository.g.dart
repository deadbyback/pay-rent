// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_charge_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chargeRepository)
final chargeRepositoryProvider = ChargeRepositoryProvider._();

final class ChargeRepositoryProvider
    extends
        $FunctionalProvider<
          ChargeRepository,
          ChargeRepository,
          ChargeRepository
        >
    with $Provider<ChargeRepository> {
  ChargeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chargeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chargeRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChargeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChargeRepository create(Ref ref) {
    return chargeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChargeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChargeRepository>(value),
    );
  }
}

String _$chargeRepositoryHash() => r'dec9b7b99e772dbd776558289807e85a8e501704';
