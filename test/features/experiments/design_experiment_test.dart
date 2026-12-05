import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/experiments/data/remote_experiment_source.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';

void main() {
  final start = DateTime.utc(2026, 12, 1, 9);
  const config = ExperimentConfig(id: 'design-test', active: true);
  final enrollment = Enrollment(
    experimentId: 'design-test',
    startedAt: start,
    first: UiDesign.fresh,
    tester: 'tester-1',
  );

  DesignState resolve({
    bool available = true,
    ExperimentConfig config = config,
    Enrollment? enrollment,
    DesignOverride? override,
    UiDesign? chosen,
    int day = 0,
  }) => resolveDesign(
    newDesignAvailable: available,
    config: config,
    enrollment: enrollment,
    override: override,
    chosen: chosen,
    now: start.add(Duration(days: day, hours: 1)),
  );

  group('resolveDesign', () {
    test('a build without the new design always shows the classic one', () {
      final state = resolve(
        available: false,
        enrollment: enrollment,
        override: const DesignOverride(UiDesign.fresh),
      );
      expect(state.design, UiDesign.classic);
      expect(state.source, DesignSource.onlyClassic);
      expect(state.inTest, isFalse);
    });

    test('outside the test the classic design is the default', () {
      final state = resolve();
      expect(state.design, UiDesign.classic);
      expect(state.source, DesignSource.standard);
    });

    test('outside the test a manual pick holds', () {
      final state = resolve(override: const DesignOverride(UiDesign.fresh));
      expect(state.design, UiDesign.fresh);
      expect(state.source, DesignSource.manual);
    });

    test('the schedule gives the first design, then the other one', () {
      expect(resolve(enrollment: enrollment).design, UiDesign.fresh);
      expect(resolve(enrollment: enrollment, day: 13).design, UiDesign.fresh);
      final second = resolve(enrollment: enrollment, day: 14);
      expect(second.design, UiDesign.classic);
      expect(second.phase, ExperimentPhase.second);
      expect(second.source, DesignSource.scheduled);
    });

    test('a manual pick holds only within its period', () {
      const override = DesignOverride(
        UiDesign.classic,
        phase: ExperimentPhase.first,
      );
      final first = resolve(enrollment: enrollment, override: override, day: 3);
      expect(first.design, UiDesign.classic);
      expect(first.source, DesignSource.manual);

      // The next period switches the tester to the scheduled design again.
      final second = resolve(
        enrollment: enrollment,
        override: override,
        day: 15,
      );
      expect(second.design, UiDesign.classic);
      expect(second.source, DesignSource.scheduled);
      final secondFresh = resolve(
        enrollment: enrollment,
        override: const DesignOverride(
          UiDesign.fresh,
          phase: ExperimentPhase.first,
        ),
        day: 15,
      );
      expect(secondFresh.design, UiDesign.classic);
    });

    test('after both periods the tester keeps the last design until they '
        'choose', () {
      final waiting = resolve(enrollment: enrollment, day: 28);
      expect(waiting.phase, ExperimentPhase.choice);
      expect(waiting.design, UiDesign.classic);

      final chosen = resolve(
        enrollment: enrollment,
        chosen: UiDesign.fresh,
        day: 30,
      );
      expect(chosen.design, UiDesign.fresh);
      expect(chosen.source, DesignSource.chosen);
    });

    test('a winner ends the test, but the tester’s own pick wins', () {
      const decided = ExperimentConfig(
        id: 'design-test',
        active: false,
        winner: UiDesign.fresh,
      );
      final mid = resolve(
        config: decided,
        enrollment: enrollment.copyWithFirst(UiDesign.classic),
        day: 2,
      );
      expect(mid.design, UiDesign.fresh);
      expect(mid.source, DesignSource.winner);
      expect(mid.phase, ExperimentPhase.choice);

      expect(
        resolve(config: decided, chosen: UiDesign.classic).design,
        UiDesign.classic,
      );
      expect(resolve(config: decided).design, UiDesign.fresh);
    });

    test('an enrollment in another test is ignored', () {
      final state = resolve(
        config: const ExperimentConfig(id: 'next-test', active: true),
        enrollment: enrollment,
      );
      expect(state.inTest, isFalse);
      expect(state.design, UiDesign.classic);
    });
  });

  group('parsing', () {
    test('reads the remote config', () {
      final parsed = PagesExperimentConfigSource.parse({
        'design': {
          'id': 'design-test',
          'active': true,
          'periodDays': 10,
          'winner': 'new',
        },
      });
      expect(parsed?.id, 'design-test');
      expect(parsed?.active, isTrue);
      expect(parsed?.periodDays, 10);
      expect(parsed?.winner, UiDesign.fresh);
    });

    test('rejects a broken config', () {
      expect(
        PagesExperimentConfigSource.parse({
          'design': {'id': 1},
        }),
        isNull,
      );
      expect(PagesExperimentConfigSource.parse([]), isNull);
      expect(
        ExperimentConfig.tryParse({'id': 'x', 'active': true, 'periodDays': 0})
            ?.periodDays,
        14,
      );
    });

    test('an enrollment survives a round trip', () {
      final back = Enrollment.tryParse(enrollment.toJson());
      expect(back?.first, UiDesign.fresh);
      expect(back?.startedAt, start);
      expect(back?.tester, 'tester-1');
    });

    test('overrides encode their period', () {
      const override = DesignOverride(
        UiDesign.fresh,
        phase: ExperimentPhase.second,
      );
      expect(override.encode(), 'second:new');
      final back = DesignOverride.tryParse('second:new');
      expect(back?.design, UiDesign.fresh);
      expect(back?.phase, ExperimentPhase.second);
      expect(DesignOverride.tryParse('classic')?.phase, isNull);
      expect(DesignOverride.tryParse('later:new'), isNull);
    });
  });
}

extension on Enrollment {
  Enrollment copyWithFirst(UiDesign first) => Enrollment(
    experimentId: experimentId,
    startedAt: startedAt,
    first: first,
    tester: tester,
  );
}
