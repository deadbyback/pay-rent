// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tariff_catalog.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The tariff directory. Loads the bundled copy; empty for a property
/// whose region pack has no directory, so prices are typed in.

@ProviderFor(tariffCatalog)
final tariffCatalogProvider = TariffCatalogProvider._();

/// The tariff directory. Loads the bundled copy; empty for a property
/// whose region pack has no directory, so prices are typed in.

final class TariffCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<TariffCatalog>,
          TariffCatalog,
          FutureOr<TariffCatalog>
        >
    with $FutureModifier<TariffCatalog>, $FutureProvider<TariffCatalog> {
  /// The tariff directory. Loads the bundled copy; empty for a property
  /// whose region pack has no directory, so prices are typed in.
  TariffCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tariffCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tariffCatalogHash();

  @$internal
  @override
  $FutureProviderElement<TariffCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TariffCatalog> create(Ref ref) {
    return tariffCatalog(ref);
  }
}

String _$tariffCatalogHash() => r'a9336d8c78a83604aed7dabb34d35ad12865ebfd';
