/// What the user writes on the feedback screen.
final class FeedbackDraft {
  const new({required this.message, this.contact, this.photoPath});

  final String message;

  /// Email or messenger handle, if the user wants a reply.
  final String? contact;

  /// A meter photo or screenshot the user attached.
  final String? photoPath;
}

/// How feedback left the app.
enum FeedbackDelivery {
  /// Sent straight to the developer's crash and feedback inbox.
  sent,

  /// Handed to the share sheet, because crash reporting is off or not set
  /// up in this build; the user picks email or a messenger.
  shared,
}

abstract interface class FeedbackSender {
  Future<FeedbackDelivery> send(FeedbackDraft draft);
}

/// Crash and error reports, sent only when the build has a reporting key
/// and the user hasn't turned reports off.
abstract interface class CrashReporter {
  /// Whether this build has a reporting key (release builds from CI).
  bool get configured;

  /// Whether reports are being sent right now.
  bool get running;

  Future<void> start();

  Future<void> stop();

  /// Sends [draft] with the app version and device model. Only while
  /// [running].
  Future<void> sendFeedback(FeedbackDraft draft);
}
