// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(setUpProperty)
final setUpPropertyProvider = SetUpPropertyProvider._();

final class SetUpPropertyProvider
    extends $FunctionalProvider<SetUpProperty, SetUpProperty, SetUpProperty>
    with $Provider<SetUpProperty> {
  SetUpPropertyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setUpPropertyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setUpPropertyHash();

  @$internal
  @override
  $ProviderElement<SetUpProperty> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SetUpProperty create(Ref ref) {
    return setUpProperty(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetUpProperty value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetUpProperty>(value),
    );
  }
}

String _$setUpPropertyHash() => r'537ec337d5fe3534e1ac5e8e0d6a496ae38857e4';
