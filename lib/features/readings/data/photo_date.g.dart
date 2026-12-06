// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_date.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(photoDateReader)
final photoDateReaderProvider = PhotoDateReaderProvider._();

final class PhotoDateReaderProvider
    extends
        $FunctionalProvider<PhotoDateReader, PhotoDateReader, PhotoDateReader>
    with $Provider<PhotoDateReader> {
  PhotoDateReaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoDateReaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoDateReaderHash();

  @$internal
  @override
  $ProviderElement<PhotoDateReader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoDateReader create(Ref ref) {
    return photoDateReader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoDateReader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoDateReader>(value),
    );
  }
}

String _$photoDateReaderHash() => r'064c5340110f56a2030a941c0a1597eeba498623';
