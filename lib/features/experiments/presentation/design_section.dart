import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// The design switch and the usage-stats switch on the More tab. Hidden in
/// builds that only have the classic design.
class DesignSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(newDesignAvailableProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final state = ref.watch(designControllerProvider);
    final config = ref.watch(experimentConfigControllerProvider);
    final enrollment = state.enrollment;
    final inPeriod =
        enrollment != null && state.phase != ExperimentPhase.choice;
    final subtitle = switch (state) {
      _ when inPeriod && state.source == DesignSource.manual =>
        l10n.designTestManual,
      _ when inPeriod => l10n.designTestDay(
        enrollment.dayAt(ref.watch(clockProvider).now()) + 1,
        2 * config.periodDays,
      ),
      _ => l10n.designSubtitle,
    };
    final possible = ref.watch(usageStatsPossibleProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Symbols.palette_rounded),
          title: Text(l10n.designTitle),
          subtitle: Text(subtitle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<UiDesign>(
            key: const Key('settings.design'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: UiDesign.classic,
                label: Text(l10n.designClassic),
              ),
              ButtonSegment(value: UiDesign.fresh, label: Text(l10n.designNew)),
            ],
            selected: {state.design},
            onSelectionChanged: (selection) => ref
                .read(designControllerProvider.notifier)
                .select(selection.single),
          ),
        ),
        if (state.inTest && ref.watch(crashReporterConfiguredProvider))
          SwitchListTile(
            key: const Key('settings.usageStats'),
            secondary: const Icon(Symbols.query_stats_rounded),
            title: Text(l10n.usageStats),
            subtitle: Text(
              possible
                  ? l10n.usageStatsSubtitle
                  : l10n.usageStatsNeedsCrashReports,
            ),
            value: possible && ref.watch(usageStatsEnabledProvider),
            onChanged: possible
                ? (enabled) => ref
                      .read(usageStatsEnabledProvider.notifier)
                      .set(enabled: enabled)
                : null,
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
