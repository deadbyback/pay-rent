// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suppliers_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Submissions of a meter, newest first.

@ProviderFor(meterSubmissions)
final meterSubmissionsProvider = MeterSubmissionsFamily._();

/// Submissions of a meter, newest first.

final class MeterSubmissionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Submission>>,
          List<Submission>,
          Stream<List<Submission>>
        >
    with $FutureModifier<List<Submission>>, $StreamProvider<List<Submission>> {
  /// Submissions of a meter, newest first.
  MeterSubmissionsProvider._({
    required MeterSubmissionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterSubmissionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterSubmissionsHash();

  @override
  String toString() {
    return r'meterSubmissionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Submission>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Submission>> create(Ref ref) {
    final argument = this.argument as String;
    return meterSubmissions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterSubmissionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterSubmissionsHash() => r'468cb9d96df04cc7534207fb675bd77e660c3a55';

/// Submissions of a meter, newest first.

final class MeterSubmissionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Submission>>, String> {
  MeterSubmissionsFamily._()
    : super(
        retry: null,
        name: r'meterSubmissionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Submissions of a meter, newest first.

  MeterSubmissionsProvider call(String meterId) =>
      MeterSubmissionsProvider._(argument: meterId, from: this);

  @override
  String toString() => r'meterSubmissionsProvider';
}

/// When each meter of the current property was last sent to its supplier.

@ProviderFor(lastSubmitted)
final lastSubmittedProvider = LastSubmittedProvider._();

/// When each meter of the current property was last sent to its supplier.

final class LastSubmittedProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, DateTime>>,
          Map<String, DateTime>,
          Stream<Map<String, DateTime>>
        >
    with
        $FutureModifier<Map<String, DateTime>>,
        $StreamProvider<Map<String, DateTime>> {
  /// When each meter of the current property was last sent to its supplier.
  LastSubmittedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastSubmittedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastSubmittedHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, DateTime>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, DateTime>> create(Ref ref) {
    return lastSubmitted(ref);
  }
}

String _$lastSubmittedHash() => r'5769fe5a15b5357e649d1a705ea9ba1b2fd95500';

/// Where a meter stands with its supplier; `null` without one.

@ProviderFor(submissionStatus)
final submissionStatusProvider = SubmissionStatusFamily._();

/// Where a meter stands with its supplier; `null` without one.

final class SubmissionStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SubmissionStatus?>,
          SubmissionStatus?,
          FutureOr<SubmissionStatus?>
        >
    with
        $FutureModifier<SubmissionStatus?>,
        $FutureProvider<SubmissionStatus?> {
  /// Where a meter stands with its supplier; `null` without one.
  SubmissionStatusProvider._({
    required SubmissionStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'submissionStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$submissionStatusHash();

  @override
  String toString() {
    return r'submissionStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SubmissionStatus?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SubmissionStatus?> create(Ref ref) {
    final argument = this.argument as String;
    return submissionStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SubmissionStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$submissionStatusHash() => r'97c624c0559eb5819e4e5df3ef6ce5939b962d53';

/// Where a meter stands with its supplier; `null` without one.

final class SubmissionStatusFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SubmissionStatus?>, String> {
  SubmissionStatusFamily._()
    : super(
        retry: null,
        name: r'submissionStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Where a meter stands with its supplier; `null` without one.

  SubmissionStatusProvider call(String meterId) =>
      SubmissionStatusProvider._(argument: meterId, from: this);

  @override
  String toString() => r'submissionStatusProvider';
}

/// Supplier names of the current property's meters, by meter id.

@ProviderFor(meterSupplierNames)
final meterSupplierNamesProvider = MeterSupplierNamesFamily._();

/// Supplier names of the current property's meters, by meter id.

final class MeterSupplierNamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// Supplier names of the current property's meters, by meter id.
  MeterSupplierNamesProvider._({
    required MeterSupplierNamesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'meterSupplierNamesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$meterSupplierNamesHash();

  @override
  String toString() {
    return r'meterSupplierNamesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    final argument = this.argument as String;
    return meterSupplierNames(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MeterSupplierNamesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$meterSupplierNamesHash() =>
    r'ce0a6013d23a95c4f8ac0cdee4093b412a751a0e';

/// Supplier names of the current property's meters, by meter id.

final class MeterSupplierNamesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, String>>, String> {
  MeterSupplierNamesFamily._()
    : super(
        retry: null,
        name: r'meterSupplierNamesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Supplier names of the current property's meters, by meter id.

  MeterSupplierNamesProvider call(String languageCode) =>
      MeterSupplierNamesProvider._(argument: languageCode, from: this);

  @override
  String toString() => r'meterSupplierNamesProvider';
}
