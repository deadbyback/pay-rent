// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'readings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Readings of a meter, oldest first.

@ProviderFor(meterReadings)
final meterReadingsProvider = MeterReadingsFamily._();

/// Readings of a meter, oldest first.

final class MeterReadingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Reading>>,
          List<Reading>,
          Stream<List<Reading>>
        >
    with $FutureModifier<List<Reading>>, $StreamProvider<List<Reading>> {
  /// Readings of a meter, oldest first.
  MeterReadingsProvider._({
    required MeterReadingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterReadingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterReadingsHash();

  @override
  String toString() {
    return r'meterReadingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Reading>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Reading>> create(Ref ref) {
    final argument = this.argument as String;
    return meterReadings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterReadingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterReadingsHash() => r'f1ba64f6b874ce3b64e3e520440ced9da3d5e9ee';

/// Readings of a meter, oldest first.

final class MeterReadingsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Reading>>, String> {
  MeterReadingsFamily._()
    : super(
        retry: null,
        name: r'meterReadingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Readings of a meter, oldest first.

  MeterReadingsProvider call(String meterId) =>
      MeterReadingsProvider._(argument: meterId, from: this);

  @override
  String toString() => r'meterReadingsProvider';
}

/// Readings of a meter with their consumption, oldest first.

@ProviderFor(meterUsage)
final meterUsageProvider = MeterUsageFamily._();

/// Readings of a meter with their consumption, oldest first.

final class MeterUsageProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ReadingUsage>>,
          List<ReadingUsage>,
          FutureOr<List<ReadingUsage>>
        >
    with
        $FutureModifier<List<ReadingUsage>>,
        $FutureProvider<List<ReadingUsage>> {
  /// Readings of a meter with their consumption, oldest first.
  MeterUsageProvider._({
    required MeterUsageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterUsageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterUsageHash();

  @override
  String toString() {
    return r'meterUsageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ReadingUsage>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ReadingUsage>> create(Ref ref) {
    final argument = this.argument as String;
    return meterUsage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterUsageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterUsageHash() => r'77fe7f8b747b593fba9dd85135a4cf4c88665b5f';

/// Readings of a meter with their consumption, oldest first.

final class MeterUsageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ReadingUsage>>, String> {
  MeterUsageFamily._()
    : super(
        retry: null,
        name: r'meterUsageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Readings of a meter with their consumption, oldest first.

  MeterUsageProvider call(String meterId) =>
      MeterUsageProvider._(argument: meterId, from: this);

  @override
  String toString() => r'meterUsageProvider';
}

/// Absolute file path of a stored photo, or `null` if it is gone.

@ProviderFor(photoPath)
final photoPathProvider = PhotoPathFamily._();

/// Absolute file path of a stored photo, or `null` if it is gone.

final class PhotoPathProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// Absolute file path of a stored photo, or `null` if it is gone.
  PhotoPathProvider._({
    required PhotoPathFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'photoPathProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$photoPathHash();

  @override
  String toString() {
    return r'photoPathProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as String;
    return photoPath(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PhotoPathProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$photoPathHash() => r'e7488431a7fc09ec7ff66e0aab262b06f789f0a0';

/// Absolute file path of a stored photo, or `null` if it is gone.

final class PhotoPathFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, String> {
  PhotoPathFamily._()
    : super(
        retry: null,
        name: r'photoPathProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Absolute file path of a stored photo, or `null` if it is gone.

  PhotoPathProvider call(String photoId) =>
      PhotoPathProvider._(argument: photoId, from: this);

  @override
  String toString() => r'photoPathProvider';
}
