/// The crossover test of the classic and the new interface.
///
/// Every tester lives two periods with the two designs in a random order,
/// then picks the one they keep. Comparing the same person in both designs
/// shows smaller differences than splitting a few dozen testers in two
/// groups would.
library;

/// The app's interface designs.
enum UiDesign {
  classic('classic'),
  fresh('new');

  new(this.code);

  /// Stable name for preferences, metrics and the remote config.
  final String code;

  UiDesign get other => this == classic ? fresh : classic;

  static UiDesign? tryParse(String? code) =>
      values.where((design) => design.code == code).firstOrNull;
}

/// Where a tester is in the test.
enum ExperimentPhase {
  /// The first period, with [Enrollment.first].
  first('first'),

  /// The second period, with the other design.
  second('second'),

  /// Both periods are over: the tester keeps the design they chose.
  choice('choice');

  new(this.code);

  final String code;

  static ExperimentPhase? tryParse(String? code) =>
      values.where((phase) => phase.code == code).firstOrNull;
}

/// What the remote config says about the test. Lets the developer start
/// and stop it, or give everyone the winner, without a release.
class ExperimentConfig {
  const new({
    required this.id,
    required this.active,
    this.periodDays = 14,
    this.winner,
  });

  /// Parses the `design` object of `experiments.json`; `null` when it
  /// isn't one.
  static ExperimentConfig? tryParse(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final active = json['active'];
    if (id is! String || id.isEmpty || active is! bool) return null;
    final days = json['periodDays'];
    return ExperimentConfig(
      id: id,
      active: active,
      periodDays: days is int && days > 0 ? days : 14,
      winner: UiDesign.tryParse(json['winner'] as String?),
    );
  }

  /// Until the developer turns the test on, nobody is enrolled.
  static const off = ExperimentConfig(id: 'design-2026-12', active: false);

  /// Testers enrolled under another id start over.
  final String id;

  /// New testers are enrolled only while the test is active; those already
  /// in it keep going either way.
  final bool active;

  final int periodDays;

  /// The design everyone gets once the test is decided.
  final UiDesign? winner;

  Map<String, Object?> toJson() => {
    'id': id,
    'active': active,
    'periodDays': periodDays,
    'winner': winner?.code,
  };
}

/// One tester's place in the test, kept on the phone.
class Enrollment {
  const new({
    required this.experimentId,
    required this.startedAt,
    required this.first,
    required this.tester,
  });

  static Enrollment? tryParse(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['experimentId'];
    final started = DateTime.tryParse(json['startedAt'] as String? ?? '');
    final first = UiDesign.tryParse(json['first'] as String?);
    final tester = json['tester'];
    if (id is! String || started == null || first == null) return null;
    if (tester is! String || tester.isEmpty) return null;
    return Enrollment(
      experimentId: id,
      startedAt: started.toUtc(),
      first: first,
      tester: tester,
    );
  }

  final String experimentId;
  final DateTime startedAt;

  /// The design of the first period, chosen at random.
  final UiDesign first;

  /// A random id that only ties one tester's metrics together, so that
  /// both designs can be compared for the same person. Not linked to
  /// anything else.
  final String tester;

  /// Whole days since the tester joined.
  int dayAt(DateTime now) => now.toUtc().difference(startedAt).inDays;

  ExperimentPhase phaseAt(DateTime now, int periodDays) {
    final day = dayAt(now);
    if (day < periodDays) return ExperimentPhase.first;
    if (day < 2 * periodDays) return ExperimentPhase.second;
    return ExperimentPhase.choice;
  }

  /// The design the schedule gives in [phase].
  UiDesign scheduled(ExperimentPhase phase) =>
      phase == ExperimentPhase.first ? first : first.other;

  Map<String, Object?> toJson() => {
    'experimentId': experimentId,
    'startedAt': startedAt.toIso8601String(),
    'first': first.code,
    'tester': tester,
  };
}

/// A design the user picked by hand in More. During a test period it holds
/// only until the period ends, so that everyone sees both designs.
class DesignOverride {
  const new(this.design, {this.phase});

  /// Parses `<design>` or `<phase>:<design>`.
  static DesignOverride? tryParse(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    return switch (parts) {
      [final design] => switch (UiDesign.tryParse(design)) {
        final d? => DesignOverride(d),
        null => null,
      },
      [final phase, final design] => switch ((
        ExperimentPhase.tryParse(phase),
        UiDesign.tryParse(design),
      )) {
        (final p?, final d?) => DesignOverride(d, phase: p),
        _ => null,
      },
      _ => null,
    };
  }

  final UiDesign design;

  /// The test period it was made in; `null` outside a test.
  final ExperimentPhase? phase;

  String encode() =>
      phase == null ? design.code : '${phase!.code}:${design.code}';
}

/// Why the app shows the design it shows.
enum DesignSource { onlyClassic, standard, scheduled, manual, chosen, winner }

/// The design in effect and the test state behind it.
class DesignState {
  const new({
    required this.design,
    required this.source,
    this.enrollment,
    this.phase,
  });

  final UiDesign design;
  final DesignSource source;
  final Enrollment? enrollment;

  /// `null` when the tester isn't in the test.
  final ExperimentPhase? phase;

  bool get inTest => enrollment != null;
}

/// Decides the design. Pure, so that every rule is unit-tested.
///
/// Precedence: a build without the new design always shows the classic
/// one. During a test period the schedule rules, unless the user switched
/// by hand in that same period. After the test (both periods over, or a
/// winner announced): the user's own switch, their choice at the end, the
/// winner, the last period's design, the classic design.
DesignState resolveDesign({
  required bool newDesignAvailable,
  required ExperimentConfig config,
  required Enrollment? enrollment,
  required DesignOverride? override,
  required UiDesign? chosen,
  required DateTime now,
}) {
  if (!newDesignAvailable) {
    return const DesignState(
      design: UiDesign.classic,
      source: DesignSource.onlyClassic,
    );
  }
  final current = enrollment != null && enrollment.experimentId == config.id
      ? enrollment
      : null;
  final scheduledPhase = current?.phaseAt(now, config.periodDays);
  // A winner ends the test for everyone.
  final phase = config.winner != null && scheduledPhase != null
      ? ExperimentPhase.choice
      : scheduledPhase;

  DesignState state(UiDesign design, DesignSource source) => DesignState(
    design: design,
    source: source,
    enrollment: current,
    phase: phase,
  );

  if (current != null && phase != ExperimentPhase.choice) {
    return override != null && override.phase == phase
        ? state(override.design, DesignSource.manual)
        : state(current.scheduled(phase!), DesignSource.scheduled);
  }

  if (override case DesignOverride(:final design, phase: null)) {
    return state(design, DesignSource.manual);
  }
  if (chosen != null) return state(chosen, DesignSource.chosen);
  if (config.winner case final winner?) {
    return state(winner, DesignSource.winner);
  }
  if (current != null) {
    // Both periods are over but no choice yet: stay on the last one.
    return state(
      current.scheduled(ExperimentPhase.second),
      DesignSource.scheduled,
    );
  }
  return state(UiDesign.classic, DesignSource.standard);
}
