import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

class RecordingSender implements FeedbackSender {
  final drafts = <FeedbackDraft>[];

  @override
  Future<FeedbackDelivery> send(FeedbackDraft draft) async {
    drafts.add(draft);
    return FeedbackDelivery.sent;
  }
}

void main() {
  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.feedback')),
      200,
    );
  }

  testWidgets('sends a message from the More tab', (tester) async {
    final sender = RecordingSender();
    await tester.pumpApp(
      overrides: [feedbackSenderProvider.overrideWithValue(sender)],
    );
    await openMore(tester);
    await tester.tap(find.byKey(const Key('settings.feedback')));
    await tester.pumpAndSettle();

    final send = find.byKey(const Key('feedback.send'));
    expect(tester.widget<ButtonStyleButton>(send).onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('feedback.message')),
      '  The water meter photo is blurry  ',
    );
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(sender.drafts.single.message, 'The water meter photo is blurry');
    expect(sender.drafts.single.contact, isNull);
    expect(find.text('Thanks! Your feedback is sent.'), findsOneWidget);
    expect(find.byKey(const Key('feedback.message')), findsNothing);
  });

  testWidgets('hides the crash switch in builds without a reporting key', (
    tester,
  ) async {
    await tester.pumpApp();
    await openMore(tester);

    expect(find.text('Send crash reports'), findsNothing);
  });

  group('the hint under the form says how feedback leaves the app', () {
    Future<void> openForm(
      WidgetTester tester,
      FakeCrashReporter reporter,
    ) async {
      await tester.pumpApp(crashReporter: reporter);
      await openMore(tester);
      await tester.tap(find.byKey(const Key('settings.feedback')));
      await tester.pumpAndSettle();
    }

    testWidgets('a build without a reporting key shares', (tester) async {
      await openForm(tester, FakeCrashReporter());
      expect(
        find.textContaining("This build can't send feedback directly"),
        findsOneWidget,
      );
    });

    testWidgets('crash reports turned off share', (tester) async {
      await openForm(tester, FakeCrashReporter(configured: true));
      expect(find.textContaining('Crash reports are off'), findsOneWidget);
    });

    testWidgets('running crash reports send directly', (tester) async {
      await openForm(
        tester,
        FakeCrashReporter(configured: true, running: true),
      );
      expect(
        find.text('Sent with the app version and phone model, nothing else.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('turning crash reports off stops them at once', (tester) async {
    final reporter = FakeCrashReporter(configured: true, running: true);
    final container = await tester.pumpApp(crashReporter: reporter);
    await openMore(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.crashReports')),
      200,
    );
    // Clear of the navigation bar, which covers the bottom of the list.
    await tester.ensureVisible(find.byKey(const Key('settings.crashReports')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings.crashReports')));
    await tester.pumpAndSettle();

    expect(reporter.running, isFalse);
    expect(container.read(crashReportsEnabledProvider), isFalse);

    await tester.tap(find.byKey(const Key('settings.crashReports')));
    await tester.pumpAndSettle();
    expect(reporter.running, isTrue);
  });
}
