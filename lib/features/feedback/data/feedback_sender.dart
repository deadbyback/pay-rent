import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:share_plus/share_plus.dart';

/// Sends feedback to Sentry while crash reporting runs, otherwise hands it
/// to the share sheet.
class AppFeedbackSender implements FeedbackSender {
  new({
    required this.reporter,
    required this.appVersion,
    Future<void> Function(ShareParams params)? share,
  }) : _share = share ?? _systemShare;

  final CrashReporter reporter;

  /// Version and build number, for feedback shared as text.
  final Future<String> Function() appVersion;

  final Future<void> Function(ShareParams params) _share;

  static Future<void> _systemShare(ShareParams params) =>
      SharePlus.instance.share(params);

  @override
  Future<FeedbackDelivery> send(FeedbackDraft draft) async {
    if (reporter.running) {
      await reporter.sendFeedback(draft);
      return FeedbackDelivery.sent;
    }
    final photoPath = draft.photoPath;
    await _share(
      ShareParams(
        subject: 'Pay Rent feedback',
        text: [
          draft.message,
          if (draft.contact case final contact?) 'Contact: $contact',
          'Pay Rent ${await appVersion()}',
        ].join('\n\n'),
        files: photoPath == null
            ? null
            : [XFile(photoPath, mimeType: 'image/jpeg')],
      ),
    );
    return FeedbackDelivery.shared;
  }
}
