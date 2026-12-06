import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/experiments/data/experiment_store.dart';
import 'package:pay_rent/features/experiments/data/remote_experiment_source.dart';
import 'package:pay_rent/features/experiments/data/usage_metrics.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/design_metrics.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'experiment_providers.g.dart';

/// Whether this build has the new design. Override with `false` to ship a
/// build with the classic design only: the test then can't start and the
/// switch in More is hidden.
@Riverpod(keepAlive: true)
bool newDesignAvailable(Ref ref) => true;

@Riverpod(keepAlive: true)
ExperimentStore experimentStore(Ref ref) =>
    ExperimentStore(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
ExperimentConfigSource experimentConfigSource(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return PagesExperimentConfigSource(client);
}

/// How often the app re-reads the remote config.
const experimentConfigInterval = Duration(hours: 12);

/// The remote config: the cached one at once, refreshed by [refresh].
@Riverpod(keepAlive: true)
class ExperimentConfigController extends _$ExperimentConfigController {
  @override
  ExperimentConfig build() =>
      ref.watch(experimentStoreProvider).config ?? ExperimentConfig.off;

  /// Fetches the config when the last check is old enough. Offline, the
  /// cached config stays.
  Future<void> refresh() async {
    if (!ref.read(newDesignAvailableProvider)) return;
    final store = ref.read(experimentStoreProvider);
    final now = ref.read(clockProvider).now();
    final checkedAt = store.configCheckedAt;
    if (checkedAt != null &&
        now.difference(checkedAt) < experimentConfigInterval) {
      return;
    }
    try {
      final config = await ref.read(experimentConfigSourceProvider).fetch();
      await store.saveConfig(now, config);
      state = config ?? ExperimentConfig.off;
    } on Exception {
      // Try again on the next launch.
    }
  }
}

/// The design in effect and the tester's place in the test.
@Riverpod(keepAlive: true)
class DesignController extends _$DesignController {
  @override
  DesignState build() {
    final store = ref.watch(experimentStoreProvider);
    return resolveDesign(
      newDesignAvailable: ref.watch(newDesignAvailableProvider),
      config: ref.watch(experimentConfigControllerProvider),
      enrollment: store.enrollment,
      override: store.override,
      chosen: store.chosen,
      now: ref.read(clockProvider).now(),
    );
  }

  /// Re-reads the state, for example when the app returns to the screen on
  /// another day and a test period may have ended.
  void refresh() => ref.invalidateSelf();

  /// Joins the test with a random first design when it is on and the
  /// tester isn't in it yet.
  Future<void> enrollIfNeeded({Random? random}) async {
    final config = ref.read(experimentConfigControllerProvider);
    if (!ref.read(newDesignAvailableProvider) ||
        !config.active ||
        config.winner != null) {
      return;
    }
    final store = ref.read(experimentStoreProvider);
    if (store.enrollment?.experimentId == config.id) return;
    final first = (random ?? Random.secure()).nextBool()
        ? UiDesign.fresh
        : UiDesign.classic;
    await store.setEnrollment(
      Enrollment(
        experimentId: config.id,
        startedAt: ref.read(clockProvider).now(),
        first: first,
        tester: const Uuid().v4(),
      ),
    );
    // A switch made before the test doesn't carry into it.
    await store.setOverride(null);
    ref.invalidateSelf();
  }

  /// The user's own pick in More.
  Future<void> select(UiDesign design) async {
    final before = state;
    if (before.design == design) return;
    final phase = before.phase == ExperimentPhase.choice ? null : before.phase;
    await ref
        .read(experimentStoreProvider)
        .setOverride(DesignOverride(design, phase: phase));
    ref.read(designMetricsProvider).switched(from: before.design, to: design);
    ref.invalidateSelf();
  }

  /// The design the tester keeps after both periods.
  Future<void> choose(UiDesign design) async {
    final store = ref.read(experimentStoreProvider);
    await store.setChosen(design);
    await store.setOverride(null);
    ref.read(designMetricsProvider).preferred(design);
    ref.invalidateSelf();
  }
}

/// Whether this build can send reports at all (it has a Sentry key).
@Riverpod(keepAlive: true)
bool crashReporterConfigured(Ref ref) =>
    ref.watch(crashReporterProvider).configured;

/// Whether usage numbers can be sent at all: the build has a Sentry key and
/// crash reports are on.
@Riverpod(keepAlive: true)
bool usageStatsPossible(Ref ref) =>
    ref.watch(crashReporterProvider).configured &&
    ref.watch(crashReportsEnabledProvider);

/// The "Help compare designs" switch. Off until the user agrees.
@Riverpod(keepAlive: true)
class UsageStatsEnabled extends _$UsageStatsEnabled {
  @override
  bool build() => ref.watch(experimentStoreProvider).usageStats;

  Future<void> set({required bool enabled}) async {
    await ref.read(experimentStoreProvider).setUsageStats(enabled: enabled);
    state = enabled;
  }
}

@Riverpod(keepAlive: true)
UsageMetrics usageMetrics(Ref ref) => const SentryUsageMetrics();

@Riverpod(keepAlive: true)
DesignMetrics designMetrics(Ref ref) => DesignMetrics(
  sink: ref.watch(usageMetricsProvider),
  enabled: () =>
      ref.read(usageStatsEnabledProvider) &&
      ref.read(usageStatsPossibleProvider),
  state: () => ref.read(designControllerProvider),
  config: () => ref.read(experimentConfigControllerProvider),
  now: () => ref.read(clockProvider).now(),
);
