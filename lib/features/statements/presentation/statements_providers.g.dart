// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statements_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Readings of the current property by meter id, oldest first.

@ProviderFor(propertyReadings)
final propertyReadingsProvider = PropertyReadingsProvider._();

/// Readings of the current property by meter id, oldest first.

final class PropertyReadingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<Reading>>>,
          Map<String, List<Reading>>,
          Stream<Map<String, List<Reading>>>
        >
    with
        $FutureModifier<Map<String, List<Reading>>>,
        $StreamProvider<Map<String, List<Reading>>> {
  /// Readings of the current property by meter id, oldest first.
  PropertyReadingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'propertyReadingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$propertyReadingsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, List<Reading>>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, List<Reading>>> create(Ref ref) {
    return propertyReadings(ref);
  }
}

String _$propertyReadingsHash() => r'd8f4cf4d7da442900b2c4f472e354b77744a6549';

/// Stored statements of the current property, oldest month first.

@ProviderFor(statementRecords)
final statementRecordsProvider = StatementRecordsProvider._();

/// Stored statements of the current property, oldest month first.

final class StatementRecordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Statement>>,
          List<Statement>,
          Stream<List<Statement>>
        >
    with $FutureModifier<List<Statement>>, $StreamProvider<List<Statement>> {
  /// Stored statements of the current property, oldest month first.
  StatementRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementRecordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<Statement>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Statement>> create(Ref ref) {
    return statementRecords(ref);
  }
}

String _$statementRecordsHash() => r'dfbd6287692b4ae3cc122793320e345388e22535';

/// The month that contains today.

@ProviderFor(currentPeriod)
final currentPeriodProvider = CurrentPeriodProvider._();

/// The month that contains today.

final class CurrentPeriodProvider
    extends $FunctionalProvider<BillingPeriod, BillingPeriod, BillingPeriod>
    with $Provider<BillingPeriod> {
  /// The month that contains today.
  CurrentPeriodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentPeriodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentPeriodHash();

  @$internal
  @override
  $ProviderElement<BillingPeriod> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BillingPeriod create(Ref ref) {
    return currentPeriod(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BillingPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BillingPeriod>(value),
    );
  }
}

String _$currentPeriodHash() => r'999145f05ddc4505ecacdc4eba8b6a92d8ac7471';

/// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
/// closed, otherwise calculated from readings and tariffs. `null` without
/// a property.

@ProviderFor(statement)
final statementProvider = StatementFamily._();

/// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
/// closed, otherwise calculated from readings and tariffs. `null` without
/// a property.

final class StatementProvider
    extends
        $FunctionalProvider<
          AsyncValue<Statement?>,
          Statement?,
          FutureOr<Statement?>
        >
    with $FutureModifier<Statement?>, $FutureProvider<Statement?> {
  /// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
  /// closed, otherwise calculated from readings and tariffs. `null` without
  /// a property.
  StatementProvider._({
    required StatementFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'statementProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$statementHash();

  @override
  String toString() {
    return r'statementProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Statement?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Statement?> create(Ref ref) {
    final argument = this.argument as String;
    return statement(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StatementProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$statementHash() => r'cfdc1ae1f69788deafb4ac5ba458d2ce4be0cbe7';

/// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
/// closed, otherwise calculated from readings and tariffs. `null` without
/// a property.

final class StatementFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Statement?>, String> {
  StatementFamily._()
    : super(
        retry: null,
        name: r'statementProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
  /// closed, otherwise calculated from readings and tariffs. `null` without
  /// a property.

  StatementProvider call(String periodKey) =>
      StatementProvider._(argument: periodKey, from: this);

  @override
  String toString() => r'statementProvider';
}

/// Months that can have a bill, newest first: from the first meter, price
/// or stored statement up to the current month.

@ProviderFor(billingPeriods)
final billingPeriodsProvider = BillingPeriodsProvider._();

/// Months that can have a bill, newest first: from the first meter, price
/// or stored statement up to the current month.

final class BillingPeriodsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BillingPeriod>>,
          List<BillingPeriod>,
          FutureOr<List<BillingPeriod>>
        >
    with
        $FutureModifier<List<BillingPeriod>>,
        $FutureProvider<List<BillingPeriod>> {
  /// Months that can have a bill, newest first: from the first meter, price
  /// or stored statement up to the current month.
  BillingPeriodsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'billingPeriodsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$billingPeriodsHash();

  @$internal
  @override
  $FutureProviderElement<List<BillingPeriod>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BillingPeriod>> create(Ref ref) {
    return billingPeriods(ref);
  }
}

String _$billingPeriodsHash() => r'e7e32153b58d1cb1b0f940eed7b13f2a8fb0b23b';

/// How the bill of [periodKey] changed against the month before; `null`
/// when either month has nothing to compare.

@ProviderFor(billChange)
final billChangeProvider = BillChangeFamily._();

/// How the bill of [periodKey] changed against the month before; `null`
/// when either month has nothing to compare.

final class BillChangeProvider
    extends
        $FunctionalProvider<
          AsyncValue<BillChange?>,
          BillChange?,
          FutureOr<BillChange?>
        >
    with $FutureModifier<BillChange?>, $FutureProvider<BillChange?> {
  /// How the bill of [periodKey] changed against the month before; `null`
  /// when either month has nothing to compare.
  BillChangeProvider._({
    required BillChangeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'billChangeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$billChangeHash();

  @override
  String toString() {
    return r'billChangeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BillChange?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BillChange?> create(Ref ref) {
    final argument = this.argument as String;
    return billChange(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BillChangeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$billChangeHash() => r'1a3770ab6a893a8fc9162c8a65c8e0d6f35d2293';

/// How the bill of [periodKey] changed against the month before; `null`
/// when either month has nothing to compare.

final class BillChangeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BillChange?>, String> {
  BillChangeFamily._()
    : super(
        retry: null,
        name: r'billChangeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How the bill of [periodKey] changed against the month before; `null`
  /// when either month has nothing to compare.

  BillChangeProvider call(String periodKey) =>
      BillChangeProvider._(argument: periodKey, from: this);

  @override
  String toString() => r'billChangeProvider';
}
