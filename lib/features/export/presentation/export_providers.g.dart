// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the exported bill of [periodKey] shows; `null` without a
/// property or a statement.

@ProviderFor(billDocument)
final billDocumentProvider = BillDocumentFamily._();

/// What the exported bill of [periodKey] shows; `null` without a
/// property or a statement.

final class BillDocumentProvider
    extends
        $FunctionalProvider<
          AsyncValue<BillDocument?>,
          BillDocument?,
          FutureOr<BillDocument?>
        >
    with $FutureModifier<BillDocument?>, $FutureProvider<BillDocument?> {
  /// What the exported bill of [periodKey] shows; `null` without a
  /// property or a statement.
  BillDocumentProvider._({
    required BillDocumentFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'billDocumentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$billDocumentHash();

  @override
  String toString() {
    return r'billDocumentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BillDocument?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BillDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return billDocument(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BillDocumentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$billDocumentHash() => r'00c050aa941bca0d78eaa25490bf50c44d2d762c';

/// What the exported bill of [periodKey] shows; `null` without a
/// property or a statement.

final class BillDocumentFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BillDocument?>, String> {
  BillDocumentFamily._()
    : super(
        retry: null,
        name: r'billDocumentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the exported bill of [periodKey] shows; `null` without a
  /// property or a statement.

  BillDocumentProvider call(String periodKey) =>
      BillDocumentProvider._(argument: periodKey, from: this);

  @override
  String toString() => r'billDocumentProvider';
}

/// The language bills are exported in (FR-25), remembered between
/// exports. `null` until chosen: the app language is used.

@ProviderFor(ExportLanguageController)
final exportLanguageControllerProvider = ExportLanguageControllerProvider._();

/// The language bills are exported in (FR-25), remembered between
/// exports. `null` until chosen: the app language is used.
final class ExportLanguageControllerProvider
    extends $NotifierProvider<ExportLanguageController, AppLanguage?> {
  /// The language bills are exported in (FR-25), remembered between
  /// exports. `null` until chosen: the app language is used.
  ExportLanguageControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportLanguageControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportLanguageControllerHash();

  @$internal
  @override
  ExportLanguageController create() => ExportLanguageController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage?>(value),
    );
  }
}

String _$exportLanguageControllerHash() =>
    r'fe2ae761fa33bd8b2ede0da590ba06dd5cd40de3';

/// The language bills are exported in (FR-25), remembered between
/// exports. `null` until chosen: the app language is used.

abstract class _$ExportLanguageController extends $Notifier<AppLanguage?> {
  AppLanguage? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLanguage?, AppLanguage?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLanguage?, AppLanguage?>,
              AppLanguage?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
