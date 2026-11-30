import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Reports crashes and feedback to Sentry (EU region).
///
/// The key comes from `--dart-define=SENTRY_DSN=...`, which only the
/// Release workflow passes; without it nothing is ever sent. Reports carry
/// the error, the app version and the device model, never the user's data:
/// no screenshots, no view hierarchy and no personal info.
class SentryCrashReporter implements CrashReporter {
  const new({this.dsn = const String.fromEnvironment('SENTRY_DSN')});

  final String dsn;

  @override
  bool get configured => dsn.isNotEmpty;

  @override
  bool get running => Sentry.isEnabled;

  @override
  Future<void> start() async {
    if (!configured || running) return;
    await SentryFlutter.init((options) {
      options
        ..dsn = dsn
        ..environment = kReleaseMode ? 'production' : 'debug'
        ..sendDefaultPii = false
        ..attachScreenshot = false
        ..attachViewHierarchy = false;
    });
  }

  @override
  Future<void> stop() => Sentry.close();

  @override
  Future<void> sendFeedback(FeedbackDraft draft) async {
    final photoPath = draft.photoPath;
    final contact = draft.contact;
    await Sentry.captureFeedback(
      SentryFeedback(
        message: contact == null
            ? draft.message
            : '${draft.message}\n\nContact: $contact',
      ),
      hint: photoPath == null
          ? null
          : Hint.withAttachment(
              SentryAttachment.fromUint8List(
                await File(photoPath).readAsBytes(),
                p.basename(photoPath),
                contentType: 'image/jpeg',
              ),
            ),
    );
  }
}
