import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/feedback/data/feedback_sender.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:share_plus/share_plus.dart';

import '../../helpers/fakes.dart';

void main() {
  const draft = FeedbackDraft(
    message: 'The gas meter reads 6357 instead of 06357',
    contact: '@tester',
    photoPath: '/tmp/meter.jpg',
  );

  test('sends to the inbox while crash reporting runs', () async {
    final reporter = FakeCrashReporter(configured: true, running: true);
    final shared = <ShareParams>[];
    final sender = AppFeedbackSender(
      reporter: reporter,
      appVersion: () async => '0.1.0 (7)',
      share: (params) async => shared.add(params),
    );

    expect(await sender.send(draft), FeedbackDelivery.sent);
    expect(reporter.feedback, [draft]);
    expect(shared, isEmpty);
  });

  test('opens the share sheet when crash reporting is off', () async {
    final reporter = FakeCrashReporter(configured: true);
    final shared = <ShareParams>[];
    final sender = AppFeedbackSender(
      reporter: reporter,
      appVersion: () async => '0.1.0 (7)',
      share: (params) async => shared.add(params),
    );

    expect(await sender.send(draft), FeedbackDelivery.shared);
    expect(reporter.feedback, isEmpty);
    final params = shared.single;
    expect(params.text, contains(draft.message));
    expect(params.text, contains('Contact: @tester'));
    expect(params.text, contains('Pay Rent 0.1.0 (7)'));
    expect(params.files?.single.path, '/tmp/meter.jpg');
  });
}
