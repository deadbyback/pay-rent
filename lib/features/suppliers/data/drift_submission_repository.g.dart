// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_submission_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(submissionRepository)
final submissionRepositoryProvider = SubmissionRepositoryProvider._();

final class SubmissionRepositoryProvider
    extends
        $FunctionalProvider<
          SubmissionRepository,
          SubmissionRepository,
          SubmissionRepository
        >
    with $Provider<SubmissionRepository> {
  SubmissionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submissionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$submissionRepositoryHash();

  @$internal
  @override
  $ProviderElement<SubmissionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubmissionRepository create(Ref ref) {
    return submissionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubmissionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubmissionRepository>(value),
    );
  }
}

String _$submissionRepositoryHash() =>
    r'ed9ba84b00ab38d28b4c2e2289144d4b22736248';
