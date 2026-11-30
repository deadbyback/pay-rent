import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'submit_actions.g.dart';

/// Copies text and opens supplier channels. An interface so tests need
/// neither a clipboard nor other apps.
abstract interface class SubmitActions {
  Future<void> copy(String text);

  /// Opens [uri] in its own app (Telegram, Viber, the dialer, a browser).
  /// `false` when nothing on the phone can open it.
  Future<bool> open(Uri uri);
}

class PlatformSubmitActions implements SubmitActions {
  const new();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
SubmitActions submitActions(Ref ref) => const PlatformSubmitActions();
