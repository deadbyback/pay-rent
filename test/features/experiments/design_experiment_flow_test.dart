import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import 'fakes.dart';

void main() {
  late RecordingUsageMetrics metrics;
  late FakeConfigSource source;

  Future<ProviderContainer> pump(WidgetTester tester, {bool available = true}) {
    metrics = RecordingUsageMetrics();
    source = FakeConfigSource(
      const ExperimentConfig(id: 'design-test', active: true),
    );
    return tester.pumpApp(
      crashReporter: FakeCrashReporter(configured: true, running: true),
      overrides: [
        newDesignAvailableProvider.overrideWithValue(available),
        experimentConfigSourceProvider.overrideWithValue(source),
        usageMetricsProvider.overrideWithValue(metrics),
      ],
    );
  }

  Future<void> resume(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.design')),
      200,
    );
  }

  testWidgets('a build without the new design shows no test', (tester) async {
    await pump(tester, available: false);
    expect(source.fetches, 0);
    expect(find.text('Help pick the design'), findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings.design')), findsNothing);
  });

  testWidgets('enrolls, asks for consent and runs both periods', (
    tester,
  ) async {
    final container = await pump(tester);

    // Enrolled at once, with consent asked before anything is sent.
    final state = container.read(designControllerProvider);
    expect(state.inTest, isTrue);
    expect(state.phase, ExperimentPhase.first);
    final first = state.enrollment!.first;
    expect(state.design, first);
    expect(find.text('Help pick the design'), findsOneWidget);
    expect(metrics.sent, isEmpty);

    await tester.tap(find.byKey(const Key('designConsent.agree')));
    await tester.pumpAndSettle();
    expect(container.read(usageStatsEnabledProvider), isTrue);

    // A manual switch is measured and holds for this period.
    await openMore(tester);
    expect(find.text('Design test: day 1 of 28'), findsOneWidget);
    await tester.tap(find.text(first == UiDesign.classic ? 'New' : 'Classic'));
    await tester.pumpAndSettle();
    expect(container.read(designControllerProvider).design, first.other);
    expect(
      metrics.named('design.switched').single.attributes['to'],
      first.other.code,
    );
    expect(find.text('Your pick holds until this period ends'), findsOneWidget);

    // Two weeks later: a score for the first design, then the other one.
    (container.read(clockProvider) as FakeClock).current = testNow.add(
      const Duration(days: 15),
    );
    await resume(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.byKey(const Key('designRating.4')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('designRating.send')));
    await tester.pumpAndSettle();
    final rating = metrics.named('design.rating').single;
    expect(rating.value, 4);
    expect(rating.attributes['rated_design'], first.code);
    expect(rating.attributes['phase'], 'second');
    final now = container.read(designControllerProvider);
    expect(now.design, first.other);
    expect(now.source, DesignSource.scheduled);

    // After both periods: a second score and the final choice.
    (container.read(clockProvider) as FakeClock).current = testNow.add(
      const Duration(days: 29),
    );
    await resume(tester);
    await tester.tap(find.byKey(const Key('designRating.2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('designRating.send')));
    await tester.pumpAndSettle();
    expect(find.text('Which design do you keep?'), findsOneWidget);
    await tester.tap(find.byKey(Key('designChoice.${first.code}')));
    await tester.pumpAndSettle();
    expect(container.read(designControllerProvider).design, first);
    expect(
      metrics.named('design.preference').single.attributes['preferred'],
      first.code,
    );

    // Questions are asked once.
    await resume(tester);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('declining consent still runs the test, without metrics', (
    tester,
  ) async {
    final container = await pump(tester);
    await tester.tap(find.byKey(const Key('designConsent.decline')));
    await tester.pumpAndSettle();
    expect(container.read(usageStatsEnabledProvider), isFalse);

    (container.read(clockProvider) as FakeClock).current = testNow.add(
      const Duration(days: 15),
    );
    await resume(tester);
    // No score without consent, only the notice about the switch.
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(metrics.sent, isEmpty);
  });
}
