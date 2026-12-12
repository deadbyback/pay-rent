// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier_catalog.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(supplierCatalog)
final supplierCatalogProvider = SupplierCatalogProvider._();

final class SupplierCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<SupplierCatalog>,
          SupplierCatalog,
          FutureOr<SupplierCatalog>
        >
    with $FutureModifier<SupplierCatalog>, $FutureProvider<SupplierCatalog> {
  SupplierCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supplierCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supplierCatalogHash();

  @$internal
  @override
  $FutureProviderElement<SupplierCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SupplierCatalog> create(Ref ref) {
    return supplierCatalog(ref);
  }
}

String _$supplierCatalogHash() => r'64d2ef19c64c3a5aeaeaf425645f34aca989ccb9';
