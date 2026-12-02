// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tariffs_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Charges of the current property; empty while there is no property.

@ProviderFor(charges)
final chargesProvider = ChargesProvider._();

/// Charges of the current property; empty while there is no property.

final class ChargesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Charge>>,
          List<Charge>,
          Stream<List<Charge>>
        >
    with $FutureModifier<List<Charge>>, $StreamProvider<List<Charge>> {
  /// Charges of the current property; empty while there is no property.
  ChargesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chargesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chargesHash();

  @$internal
  @override
  $StreamProviderElement<List<Charge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Charge>> create(Ref ref) {
    return charges(ref);
  }
}

String _$chargesHash() => r'935dff45044d4c030c49b405794c989f6108ae07';

/// Charges of [propertyId], whichever property is current.

@ProviderFor(propertyCharges)
final propertyChargesProvider = PropertyChargesFamily._();

/// Charges of [propertyId], whichever property is current.

final class PropertyChargesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Charge>>,
          List<Charge>,
          Stream<List<Charge>>
        >
    with $FutureModifier<List<Charge>>, $StreamProvider<List<Charge>> {
  /// Charges of [propertyId], whichever property is current.
  PropertyChargesProvider._({
    required PropertyChargesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'propertyChargesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$propertyChargesHash();

  @override
  String toString() {
    return r'propertyChargesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Charge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Charge>> create(Ref ref) {
    final argument = this.argument as String;
    return propertyCharges(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PropertyChargesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$propertyChargesHash() => r'9ee768c167a54565811a36664bfd23eab5616164';

/// Charges of [propertyId], whichever property is current.

final class PropertyChargesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Charge>>, String> {
  PropertyChargesFamily._()
    : super(
        retry: null,
        name: r'propertyChargesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Charges of [propertyId], whichever property is current.

  PropertyChargesProvider call(String propertyId) =>
      PropertyChargesProvider._(argument: propertyId, from: this);

  @override
  String toString() => r'propertyChargesProvider';
}

/// One charge, or `null` once it is deleted.

@ProviderFor(charge)
final chargeProvider = ChargeFamily._();

/// One charge, or `null` once it is deleted.

final class ChargeProvider
    extends $FunctionalProvider<AsyncValue<Charge?>, Charge?, Stream<Charge?>>
    with $FutureModifier<Charge?>, $StreamProvider<Charge?> {
  /// One charge, or `null` once it is deleted.
  ChargeProvider._({
    required ChargeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chargeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chargeHash();

  @override
  String toString() {
    return r'chargeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Charge?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Charge?> create(Ref ref) {
    final argument = this.argument as String;
    return charge(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChargeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chargeHash() => r'92cdafa541b7f59b04d0bd9b6185b0b93d2a4e5c';

/// One charge, or `null` once it is deleted.

final class ChargeFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Charge?>, String> {
  ChargeFamily._()
    : super(
        retry: null,
        name: r'chargeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One charge, or `null` once it is deleted.

  ChargeProvider call(String id) => ChargeProvider._(argument: id, from: this);

  @override
  String toString() => r'chargeProvider';
}

/// Suggested charges for meters and common fees not billed yet.

@ProviderFor(suggestedCharges)
final suggestedChargesProvider = SuggestedChargesProvider._();

/// Suggested charges for meters and common fees not billed yet.

final class SuggestedChargesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChargePreset>>,
          List<ChargePreset>,
          FutureOr<List<ChargePreset>>
        >
    with
        $FutureModifier<List<ChargePreset>>,
        $FutureProvider<List<ChargePreset>> {
  /// Suggested charges for meters and common fees not billed yet.
  SuggestedChargesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'suggestedChargesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$suggestedChargesHash();

  @$internal
  @override
  $FutureProviderElement<List<ChargePreset>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChargePreset>> create(Ref ref) {
    return suggestedCharges(ref);
  }
}

String _$suggestedChargesHash() => r'da53734b388c3817e5af729466f3b423baa39e61';

/// Fills charges in from the tariff directory.

@ProviderFor(catalogCharges)
final catalogChargesProvider = CatalogChargesProvider._();

/// Fills charges in from the tariff directory.

final class CatalogChargesProvider
    extends
        $FunctionalProvider<
          AsyncValue<CatalogCharges>,
          CatalogCharges,
          FutureOr<CatalogCharges>
        >
    with $FutureModifier<CatalogCharges>, $FutureProvider<CatalogCharges> {
  /// Fills charges in from the tariff directory.
  CatalogChargesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogChargesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogChargesHash();

  @$internal
  @override
  $FutureProviderElement<CatalogCharges> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CatalogCharges> create(Ref ref) {
    return catalogCharges(ref);
  }
}

String _$catalogChargesHash() => r'cedee296a8c6758d4c1eb349c2e1055b44186a71';

/// Directory prices newer than what each charge of the current property
/// has, by charge id. Prices the user dismissed are left out.

@ProviderFor(catalogUpdates)
final catalogUpdatesProvider = CatalogUpdatesProvider._();

/// Directory prices newer than what each charge of the current property
/// has, by charge id. Prices the user dismissed are left out.

final class CatalogUpdatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<CatalogRate>>>,
          Map<String, List<CatalogRate>>,
          FutureOr<Map<String, List<CatalogRate>>>
        >
    with
        $FutureModifier<Map<String, List<CatalogRate>>>,
        $FutureProvider<Map<String, List<CatalogRate>>> {
  /// Directory prices newer than what each charge of the current property
  /// has, by charge id. Prices the user dismissed are left out.
  CatalogUpdatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogUpdatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogUpdatesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, List<CatalogRate>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, List<CatalogRate>>> create(Ref ref) {
    return catalogUpdates(ref);
  }
}

String _$catalogUpdatesHash() => r'8c73575cba774b11bd504c27d64bf00f68d4d7a0';
