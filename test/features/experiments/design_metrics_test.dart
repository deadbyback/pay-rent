import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/design_metrics.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

import 'fakes.dart';

void main() {
  final start = DateTime.utc(2026, 12, 1, 6);
  final enrollment = Enrollment(
    experimentId: 'design-test',
    startedAt: start,
    first: UiDesign.classic,
    tester: 'tester-1',
  );
  const config = ExperimentConfig(id: 'design-test', active: true);

  DesignMetrics metricsFor(
    RecordingUsageMetrics sink, {
    bool enabled = true,
    DesignState? state,
  }) => DesignMetrics(
    sink: sink,
    enabled: () => enabled,
    state: () =>
        state ??
        DesignState(
          design: UiDesign.classic,
          source: DesignSource.scheduled,
          enrollment: enrollment,
          phase: ExperimentPhase.first,
        ),
    config: () => config,
    now: () => start.add(const Duration(days: 3, hours: 2)),
  );

  test('tags every event with the design, period, day and tester', () {
    final sink = RecordingUsageMetrics();
    metricsFor(sink).billOpened();
    expect(sink.sent.single.name, 'bill.opened');
    expect(sink.sent.single.attributes, {
      'experiment': 'design-test',
      'tester': 'tester-1',
      'design': 'classic',
      'design_source': 'scheduled',
      'phase': 'first',
      'first': 'classic',
      'day': 3,
    });
  });

  test('records the entry time of a reading, but not an idle screen', () {
    final sink = RecordingUsageMetrics();
    metricsFor(sink)
      ..readingSaved(
        source: ReadingSource.ocrEdited,
        elapsed: const Duration(seconds: 42, milliseconds: 500),
      )
      ..readingSaved(
        source: ReadingSource.manual,
        elapsed: const Duration(hours: 2),
      );
    expect(sink.named('reading.saved'), hasLength(2));
    final time = sink.named('reading.entry_time').single;
    expect(time.value, 42.5);
    expect(time.attributes['source'], 'ocr_edited');
  });

  test('sends nothing without consent', () {
    final sink = RecordingUsageMetrics();
    metricsFor(sink, enabled: false)
      ..billOpened()
      ..activeDay();
    expect(sink.sent, isEmpty);
  });

  test('sends nothing outside the test', () {
    final sink = RecordingUsageMetrics();
    metricsFor(
      sink,
      state: const DesignState(
        design: UiDesign.fresh,
        source: DesignSource.manual,
      ),
    ).switched(from: UiDesign.classic, to: UiDesign.fresh);
    expect(sink.sent, isEmpty);
  });
}
