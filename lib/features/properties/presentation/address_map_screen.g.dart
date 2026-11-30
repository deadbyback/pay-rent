// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_map_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The map's tile layer; tests, which have no network, replace it.

@ProviderFor(addressMapTiles)
final addressMapTilesProvider = AddressMapTilesProvider._();

/// The map's tile layer; tests, which have no network, replace it.

final class AddressMapTilesProvider
    extends $FunctionalProvider<Widget, Widget, Widget>
    with $Provider<Widget> {
  /// The map's tile layer; tests, which have no network, replace it.
  AddressMapTilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addressMapTilesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addressMapTilesHash();

  @$internal
  @override
  $ProviderElement<Widget> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Widget create(Ref ref) {
    return addressMapTiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Widget value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Widget>(value),
    );
  }
}

String _$addressMapTilesHash() => r'c7d5e55b4d374b836fb9c8594ec1c3b80f53be40';
