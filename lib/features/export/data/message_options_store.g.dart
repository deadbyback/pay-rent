// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_options_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(messageOptionsStore)
final messageOptionsStoreProvider = MessageOptionsStoreProvider._();

final class MessageOptionsStoreProvider
    extends
        $FunctionalProvider<
          MessageOptionsStore,
          MessageOptionsStore,
          MessageOptionsStore
        >
    with $Provider<MessageOptionsStore> {
  MessageOptionsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messageOptionsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messageOptionsStoreHash();

  @$internal
  @override
  $ProviderElement<MessageOptionsStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MessageOptionsStore create(Ref ref) {
    return messageOptionsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessageOptionsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessageOptionsStore>(value),
    );
  }
}

String _$messageOptionsStoreHash() =>
    r'5b1bdeda7170f3a936db323822356f3bb9194433';
