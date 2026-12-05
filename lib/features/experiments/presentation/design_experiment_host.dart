import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Runs the design test around the main tabs: reads the remote config,
/// enrolls the tester, counts active days and asks the test's questions
/// (consent, a score after each period, the final choice).
class DesignExperimentHost extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DesignExperimentHost> createState() =>
      _DesignExperimentHostState();
}

class _DesignExperimentHostState extends ConsumerState<DesignExperimentHost>
    with WidgetsBindingObserver {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check() async {
    if (_busy || !ref.read(newDesignAvailableProvider)) return;
    _busy = true;
    try {
      await ref.read(experimentConfigControllerProvider.notifier).refresh();
      final design = ref.read(designControllerProvider.notifier);
      await design.enrollIfNeeded();
      // A test period may have ended since the last look.
      design.refresh();
      await _countActiveDay();
      if (mounted) await _ask();
    } finally {
      _busy = false;
    }
  }

  Future<void> _countActiveDay() async {
    final store = ref.read(experimentStoreProvider);
    final now = DateTime.now();
    final day =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    if (store.activeDay == day) return;
    await store.setActiveDay(day);
    ref.read(designMetricsProvider).activeDay();
  }

  Future<void> _ask() async {
    final store = ref.read(experimentStoreProvider);
    final state = ref.read(designControllerProvider);
    final enrollment = state.enrollment;
    final phase = state.phase;
    if (enrollment == null || phase == null) return;
    final possible = ref.read(usageStatsPossibleProvider);

    if (possible && !store.consentAsked && phase != ExperimentPhase.choice) {
      final agreed = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => const _ConsentSheet(),
      );
      await ref
          .read(usageStatsEnabledProvider.notifier)
          .set(enabled: agreed ?? false);
      if (!mounted) return;
    }

    // Each finished period is handled once: a score, if the tester agreed
    // to stats, then what comes next.
    final ended = switch (phase) {
      ExperimentPhase.first => null,
      ExperimentPhase.second => ExperimentPhase.first,
      ExperimentPhase.choice => ExperimentPhase.second,
    };
    if (ended == null || store.rated.contains(ended)) return;
    final metrics = ref.read(designMetricsProvider);
    final endedDesign = enrollment.scheduled(ended);
    if (possible && ref.read(usageStatsEnabledProvider)) {
      final score = await showDialog<int>(
        context: context,
        builder: (context) => _RatingDialog(design: endedDesign),
      );
      if (score != null) metrics.rated(endedDesign, ended, score);
      if (!mounted) return;
    }
    await store.addRated(ended);
    if (!mounted) return;

    final l10n = context.l10n;
    if (phase == ExperimentPhase.second) {
      final now = ref.read(designControllerProvider).design;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            now == UiDesign.classic
                ? l10n.designNextClassic
                : l10n.designNextNew,
          ),
        ),
      );
      return;
    }
    if (store.chosen != null ||
        ref.read(experimentConfigControllerProvider).winner != null) {
      return;
    }
    final chosen = await showDialog<UiDesign>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ChoiceDialog(current: state.design),
    );
    if (chosen != null) {
      await ref.read(designControllerProvider.notifier).choose(chosen);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _ConsentSheet extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Symbols.palette_rounded,
              size: 40,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.designConsentTitle,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(l10n.designConsentBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('designConsent.agree'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.designConsentAgree),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('designConsent.decline'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.designConsentDecline),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingDialog extends StatefulWidget {
  const new({required this.design});

  final UiDesign design;

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  int? _score;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme.primary;
    return AlertDialog(
      title: Text(
        widget.design == UiDesign.classic
            ? l10n.designRatingTitleClassic
            : l10n.designRatingTitleNew,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.designRatingBody),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var score = 1; score <= 5; score++)
                IconButton(
                  key: Key('designRating.$score'),
                  tooltip: l10n.designRatingStar(score),
                  onPressed: () => setState(() => _score = score),
                  icon: Icon(
                    Symbols.star_rounded,
                    fill: (_score ?? 0) >= score ? 1 : 0,
                    color: color,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.designRatingSkip),
        ),
        FilledButton(
          key: const Key('designRating.send'),
          onPressed: _score == null
              ? null
              : () => Navigator.of(context).pop(_score),
          child: Text(l10n.designRatingSend),
        ),
      ],
    );
  }
}

class _ChoiceDialog extends StatelessWidget {
  const new({required this.current});

  final UiDesign current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.designChoiceTitle),
      content: Text(l10n.designChoiceBody),
      actions: [
        for (final design in UiDesign.values)
          if (design == current)
            FilledButton(
              key: Key('designChoice.${design.code}'),
              onPressed: () => Navigator.of(context).pop(design),
              child: Text(_name(l10n, design)),
            )
          else
            TextButton(
              key: Key('designChoice.${design.code}'),
              onPressed: () => Navigator.of(context).pop(design),
              child: Text(_name(l10n, design)),
            ),
      ],
    );
  }
}

String _name(AppLocalizations l10n, UiDesign design) =>
    design == UiDesign.classic ? l10n.designClassic : l10n.designNew;
