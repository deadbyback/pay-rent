// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_locator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(addressLocator)
final addressLocatorProvider = AddressLocatorProvider._();

final class AddressLocatorProvider
    extends $FunctionalProvider<AddressLocator, AddressLocator, AddressLocator>
    with $Provider<AddressLocator> {
  AddressLocatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addressLocatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addressLocatorHash();

  @$internal
  @override
  $ProviderElement<AddressLocator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AddressLocator create(Ref ref) {
    return addressLocator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddressLocator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddressLocator>(value),
    );
  }
}

String _$addressLocatorHash() => r'ce23e5087c6c95e3b82ff137479c5a5f826acbe4';
