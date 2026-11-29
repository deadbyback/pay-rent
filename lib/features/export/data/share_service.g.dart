// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(shareService)
final shareServiceProvider = ShareServiceProvider._();

final class ShareServiceProvider
    extends $FunctionalProvider<ShareService, ShareService, ShareService>
    with $Provider<ShareService> {
  ShareServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareServiceHash();

  @$internal
  @override
  $ProviderElement<ShareService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareService create(Ref ref) {
    return shareService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareService>(value),
    );
  }
}

String _$shareServiceHash() => r'0a75e33d4b782b127bca82ebf75cf498e22c126a';

@ProviderFor(exportFiles)
final exportFilesProvider = ExportFilesProvider._();

final class ExportFilesProvider
    extends $FunctionalProvider<ExportFiles, ExportFiles, ExportFiles>
    with $Provider<ExportFiles> {
  ExportFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportFilesHash();

  @$internal
  @override
  $ProviderElement<ExportFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportFiles create(Ref ref) {
    return exportFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportFiles>(value),
    );
  }
}

String _$exportFilesHash() => r'c5c1a2fff1b1d549a6662c4607b5eabc0f16f1a9';
