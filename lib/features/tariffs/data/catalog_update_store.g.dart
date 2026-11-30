// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_update_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(catalogUpdateStore)
final catalogUpdateStoreProvider = CatalogUpdateStoreProvider._();

final class CatalogUpdateStoreProvider
    extends
        $FunctionalProvider<
          CatalogUpdateStore,
          CatalogUpdateStore,
          CatalogUpdateStore
        >
    with $Provider<CatalogUpdateStore> {
  CatalogUpdateStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogUpdateStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogUpdateStoreHash();

  @$internal
  @override
  $ProviderElement<CatalogUpdateStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CatalogUpdateStore create(Ref ref) {
    return catalogUpdateStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogUpdateStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogUpdateStore>(value),
    );
  }
}

String _$catalogUpdateStoreHash() =>
    r'82b23c81245db28a89175c8191f0deb117e10a52';
