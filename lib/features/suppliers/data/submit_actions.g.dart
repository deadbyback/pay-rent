// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(submitActions)
final submitActionsProvider = SubmitActionsProvider._();

final class SubmitActionsProvider
    extends $FunctionalProvider<SubmitActions, SubmitActions, SubmitActions>
    with $Provider<SubmitActions> {
  SubmitActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submitActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$submitActionsHash();

  @$internal
  @override
  $ProviderElement<SubmitActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SubmitActions create(Ref ref) {
    return submitActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubmitActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubmitActions>(value),
    );
  }
}

String _$submitActionsHash() => r'c05377b6617c30094e22d90119b373acc3acd2d9';
