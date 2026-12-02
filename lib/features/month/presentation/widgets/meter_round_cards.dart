import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// "2 of 3" read this month, with a button to the next meter's camera.
class MeterRoundCard extends StatelessWidget {
  const new({required this.round, super.key});

  final MeterRound round;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = round.next;
    final complete = round.isComplete;
    return Card.filled(
      key: const Key('month.round'),
      color: complete ? scheme.surfaceContainerLow : scheme.secondaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  complete
                      ? Symbols.check_circle_rounded
                      : Symbols.directions_walk_rounded,
                  color: complete
                      ? scheme.primary
                      : scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    complete ? l10n.monthRoundDone : l10n.monthReadingsDue,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  l10n.monthRoundProgress(round.done, round.total),
                  key: const Key('month.round.progress'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: round.total == 0 ? 0 : round.done / round.total,
                minHeight: 6,
              ),
            ),
            if (next != null) ...[
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const Key('month.round.next'),
                  onPressed: () =>
                      context.push(AppRoutes.readingNew(next.id, scan: true)),
                  icon: const Icon(Symbols.photo_camera_rounded),
                  label: Text(
                    l10n.monthRoundNext(l10n.meterTypeName(next.type)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One meter in the month: its reading or a button to enter it, the
/// change in consumption and, this month, whether it went to the
/// supplier.
class MeterMonthCard extends ConsumerWidget {
  const new({required this.item, required this.current, super.key});

  final MeterMonth item;

  /// The month shown is the current one, so supplier status applies.
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final meter = item.meter;
    final reading = item.reading;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final status = current && reading != null && meter.supplier != null
        ? ref.watch(submissionStatusProvider(meter.id)).value
        : null;

    final valueText = reading == null
        ? null
        : [
            [
              formatDecimal(reading.value, locale),
              if (reading.valueNight case final night?)
                formatDecimal(night, locale),
            ].join(' / '),
            l10n.unitLabel(meter.unit),
            '· ${DateFormat.MMMd(locale).format(reading.takenAt)}',
          ].join(' ');

    return Card.outlined(
      key: Key('month.meter.${meter.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.meterDetail(meter.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              UtilityIcon(meter.type),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.meterTypeName(meter.type),
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valueText ?? l10n.statementMissingReading,
                      style: muted,
                    ),
                    if (item.change != null || status != null) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (item.change case final change?)
                            _ChangeChip(change: change),
                          if (status != null) _SubmissionChip(status: status),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (reading == null) ...[
                IconButton(
                  key: Key('month.scan.${meter.id}'),
                  tooltip: l10n.scanMeter,
                  onPressed: () =>
                      context.push(AppRoutes.readingNew(meter.id, scan: true)),
                  icon: const Icon(Symbols.document_scanner_rounded),
                ),
                FilledButton.tonal(
                  key: Key('month.missing.${meter.id}'),
                  onPressed: () => context.push(AppRoutes.readingNew(meter.id)),
                  child: Text(l10n.statementEnterReading),
                ),
              ] else
                Icon(
                  Symbols.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const new({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: foreground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

/// `+12 %` against the interval before: more is shown as a warning.
class _ChangeChip extends StatelessWidget {
  const new({required this.change});

  final double change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final percent = (change * 100).round();
    final up = percent > 0;
    final text = NumberFormat.decimalPattern(l10n.localeName).format(percent);
    return Tooltip(
      message: l10n.monthChangeHint,
      child: _Chip(
        key: const Key('month.meter.change'),
        icon: percent == 0
            ? Symbols.trending_flat_rounded
            : up
            ? Symbols.trending_up_rounded
            : Symbols.trending_down_rounded,
        label: l10n.monthChangePercent('${up ? '+' : ''}$text'),
        background: up ? scheme.errorContainer : scheme.surfaceContainerHigh,
        foreground: up ? scheme.onErrorContainer : scheme.onSurfaceVariant,
      ),
    );
  }
}

class _SubmissionChip extends StatelessWidget {
  const new({required this.status});

  final SubmissionStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final dates = DateFormat.MMMd(l10n.localeName);
    return switch (status.state) {
      SubmissionState.sent => _Chip(
        key: const Key('month.meter.sent'),
        icon: Symbols.done_rounded,
        label: l10n.monthSubmitSent,
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
      ),
      SubmissionState.due => _Chip(
        key: const Key('month.meter.due'),
        icon: Symbols.send_rounded,
        label: l10n.monthSubmitDue(dates.format(status.windowEnd)),
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      ),
      SubmissionState.notSent || SubmissionState.noReading => _Chip(
        key: const Key('month.meter.notSent'),
        icon: Symbols.schedule_send_rounded,
        label: l10n.monthSubmitLater(dates.format(status.windowStart)),
        background: scheme.surfaceContainerHigh,
        foreground: scheme.onSurfaceVariant,
      ),
    };
  }
}
