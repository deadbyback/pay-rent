// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'properties_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The property shown in the app. The MVP shows one property, while the
/// data model already supports several.

@ProviderFor(currentProperty)
final currentPropertyProvider = CurrentPropertyProvider._();

/// The property shown in the app. The MVP shows one property, while the
/// data model already supports several.

final class CurrentPropertyProvider
    extends
        $FunctionalProvider<AsyncValue<Property?>, Property?, Stream<Property?>>
    with $FutureModifier<Property?>, $StreamProvider<Property?> {
  /// The property shown in the app. The MVP shows one property, while the
  /// data model already supports several.
  CurrentPropertyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentPropertyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentPropertyHash();

  @$internal
  @override
  $StreamProviderElement<Property?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Property?> create(Ref ref) {
    return currentProperty(ref);
  }
}

String _$currentPropertyHash() => r'e1695da7fd29953ae19ef1550a05d87d58cd6e9e';

/// The pack of the property on screen; Ukraine until one exists.

@ProviderFor(regionPack)
final regionPackProvider = RegionPackProvider._();

/// The pack of the property on screen; Ukraine until one exists.

final class RegionPackProvider
    extends
        $FunctionalProvider<
          AsyncValue<RegionPack>,
          RegionPack,
          FutureOr<RegionPack>
        >
    with $FutureModifier<RegionPack>, $FutureProvider<RegionPack> {
  /// The pack of the property on screen; Ukraine until one exists.
  RegionPackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'regionPackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$regionPackHash();

  @$internal
  @override
  $FutureProviderElement<RegionPack> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<RegionPack> create(Ref ref) {
    return regionPack(ref);
  }
}

String _$regionPackHash() => r'5e99125b75f9a40e284f4423a4b281554873a230';
