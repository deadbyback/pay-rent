// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_statement_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(statementRepository)
final statementRepositoryProvider = StatementRepositoryProvider._();

final class StatementRepositoryProvider
    extends
        $FunctionalProvider<
          StatementRepository,
          StatementRepository,
          StatementRepository
        >
    with $Provider<StatementRepository> {
  StatementRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statementRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statementRepositoryHash();

  @$internal
  @override
  $ProviderElement<StatementRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StatementRepository create(Ref ref) {
    return statementRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatementRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatementRepository>(value),
    );
  }
}

String _$statementRepositoryHash() =>
    r'4958c301897be18ef197acafb943aa3b86606f48';
