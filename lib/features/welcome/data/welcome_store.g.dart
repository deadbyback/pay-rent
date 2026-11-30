// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'welcome_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(welcomeStore)
final welcomeStoreProvider = WelcomeStoreProvider._();

final class WelcomeStoreProvider
    extends $FunctionalProvider<WelcomeStore, WelcomeStore, WelcomeStore>
    with $Provider<WelcomeStore> {
  WelcomeStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'welcomeStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$welcomeStoreHash();

  @$internal
  @override
  $ProviderElement<WelcomeStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WelcomeStore create(Ref ref) {
    return welcomeStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WelcomeStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WelcomeStore>(value),
    );
  }
}

String _$welcomeStoreHash() => r'5ba72ed5eff6b9ca529fec3d71ef20cab384f271';
