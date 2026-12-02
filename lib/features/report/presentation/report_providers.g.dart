// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The report over the last [months] months up to the current one, or
/// over every month with [months] 0.

@ProviderFor(report)
final reportProvider = ReportFamily._();

/// The report over the last [months] months up to the current one, or
/// over every month with [months] 0.

final class ReportProvider
    extends $FunctionalProvider<AsyncValue<Report>, Report, FutureOr<Report>>
    with $FutureModifier<Report>, $FutureProvider<Report> {
  /// The report over the last [months] months up to the current one, or
  /// over every month with [months] 0.
  ReportProvider._({
    required ReportFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'reportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportHash();

  @override
  String toString() {
    return r'reportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Report> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Report> create(Ref ref) {
    final argument = this.argument as int;
    return report(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportHash() => r'0eddbf3fa7c5c9e1a81af767a0590148d3820149';

/// The report over the last [months] months up to the current one, or
/// over every month with [months] 0.

final class ReportFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Report>, int> {
  ReportFamily._()
    : super(
        retry: null,
        name: r'reportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The report over the last [months] months up to the current one, or
  /// over every month with [months] 0.

  ReportProvider call(int months) =>
      ReportProvider._(argument: months, from: this);

  @override
  String toString() => r'reportProvider';
}
