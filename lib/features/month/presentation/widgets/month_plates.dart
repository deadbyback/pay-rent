import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Days left until readings are due this month: the earliest open
/// supplier window among meters not sent yet, else the end of the month.
int daysToSubmit({
  required DateTime today,
  required BillingPeriod period,
  required Iterable<SubmissionStatus?> statuses,
}) {
  final date = DateTime.utc(today.year, today.month, today.day);
  DateTime? deadline;
  for (final status in statuses) {
    if (status == null || status.state == SubmissionState.sent) continue;
    final end = status.windowEnd;
    final day = DateTime.utc(end.year, end.month, end.day);
    if (day.isBefore(date)) continue;
    if (deadline == null || day.isBefore(deadline)) deadline = day;
  }
  final due = deadline ?? period.end;
  final days = due.difference(date).inDays;
  return days < 0 ? 0 : days;
}

/// "06 days to submit" on a two-cell drum, top right of the total plate.
class CountdownDrum extends StatelessWidget {
  const new({required this.days, super.key});

  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Semantics(
      label: l10n.monthDaysLeftLabel(days),
      excludeSemantics: true,
      child: Column(
        key: const Key('month.countdown'),
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          MeterDrum(
            value: Decimal.fromInt(days > 99 ? 99 : days),
            digits: 2,
            fractionDigits: 0,
            size: MeterDrumSize.sm,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.monthDaysToSubmit(days),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// One tick a day of the month: days gone are darker, the due day is a
/// tall tick.
class DaysStrip extends StatelessWidget {
  const new({
    required this.period,
    required this.today,
    required this.due,
    super.key,
  });

  final BillingPeriod period;
  final DateTime today;

  /// Day of the month readings are due.
  final int due;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    final count = period.end.day;
    return ExcludeSemantics(
      child: SizedBox(
        height: 16,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var day = 1; day <= count; day++) ...[
              if (day > 1) const SizedBox(width: 3),
              Expanded(
                child: Container(
                  height: day == due
                      ? 16
                      : day == today.day
                      ? 12
                      : 8,
                  decoration: BoxDecoration(
                    color: color.withValues(
                      alpha: day == due
                          ? 1
                          : day <= today.day
                          ? 0.75
                          : 0.22,
                    ),
                    borderRadius: BorderRadius.circular(2),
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

/// "Read 2 of 4" with a segment per meter.
class RoundStrip extends StatelessWidget {
  const new({required this.round, super.key});

  final MeterRound round;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      key: const Key('month.round'),
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Row(
        children: [
          Text(
            round.isComplete
                ? l10n.monthRoundDone
                : l10n.monthReadCount(round.done, round.total),
            key: const Key('month.round.progress'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < round.total; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: AnimatedContainer(
                      duration: Motion.of(context, Motion.medium),
                      height: 6,
                      decoration: BoxDecoration(
                        color: i < round.done
                            ? AppColorSchemes.windowLight
                            : scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A meter not read this month: a dark plate with its last reading on the
/// drum and a button to the camera.
class UnreadMeterPlate extends ConsumerWidget {
  const new({required this.item, required this.period, super.key});

  final MeterMonth item;
  final BillingPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final drum = context.drumColors;
    final meter = item.meter;
    final readings = ref.watch(meterReadingsProvider(meter.id)).value;
    final last = readings == null || readings.isEmpty
        ? null
        : readings.reduce((a, b) => a.takenAt.isAfter(b.takenAt) ? a : b);
    final month = DateFormat.LLLL(l10n.localeName).format(period.start);
    const ink = Color(0xFFF2F2EF);
    return Material(
      key: Key('month.meter.${meter.id}'),
      color: theme.brightness == Brightness.dark
          ? const Color(0xFF26282E)
          : drum.body,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.meterDetail(meter.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Window(lit: false, type: meter.type.name),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.meterTypeName(meter.type),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.monthMeterUnread(month),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ink.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MeterDrum(
                          value: last?.value ?? Decimal.zero,
                          digits: meter.digits,
                          fractionDigits: meter.fractionDigits,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: Key('month.missing.${meter.id}'),
                    onPressed: () =>
                        context.push(AppRoutes.readingNew(meter.id)),
                    style: TextButton.styleFrom(foregroundColor: ink),
                    child: Text(l10n.statementEnterReading),
                  ),
                  FilledButton.icon(
                    key: Key('month.scan.${meter.id}'),
                    onPressed: () => context.push(
                      AppRoutes.readingNew(meter.id, scan: true),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColorSchemes.accent,
                      foregroundColor: const Color(0xFF111111),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Icon(Symbols.photo_camera_rounded, size: 18),
                    label: Text(l10n.monthScanShort),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A meter read this month: a small plate with a lit window.
class ReadMeterPlate extends ConsumerWidget {
  const new({required this.item, required this.current, super.key});

  final MeterMonth item;

  /// The month shown is the current one, so supplier status applies.
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = l10n.localeName;
    final meter = item.meter;
    final reading = item.reading!;
    final status = current && meter.supplier != null
        ? ref.watch(submissionStatusProvider(meter.id)).value
        : null;
    final value = [
      formatDecimal(reading.value, locale),
      if (reading.valueNight case final night?) formatDecimal(night, locale),
    ].join(' / ');
    return Material(
      key: Key('month.meter.${meter.id}'),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.meterDetail(meter.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Window(lit: true, type: meter.type.name),
                  const Spacer(),
                  if (item.change case final change?) _Change(change: change),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.meterTypeName(meter.type),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text.rich(
                  TextSpan(
                    text: value,
                    children: [
                      TextSpan(
                        text: ' ${l10n.unitLabel(meter.unit)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w300,
                    letterSpacing: -0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                status == null
                    ? DateFormat.MMMd(locale).format(reading.takenAt)
                    : _submissionText(l10n, status, locale),
                key: status == null
                    ? null
                    : Key('month.meter.${status.state.name}'),
                maxLines: 2,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: status?.state == SubmissionState.due
                      ? scheme.tertiary
                      : scheme.onSurfaceVariant,
                  fontWeight: status?.state == SubmissionState.due
                      ? FontWeight.w600
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _submissionText(
    AppLocalizations l10n,
    SubmissionStatus status,
    String locale,
  ) {
    final dates = DateFormat.MMMd(locale);
    return switch (status.state) {
      SubmissionState.sent => l10n.monthSubmitSent,
      SubmissionState.due => l10n.monthSubmitDue(
        dates.format(status.windowEnd),
      ),
      SubmissionState.notSent || SubmissionState.noReading =>
        l10n.monthSubmitLater(dates.format(status.windowStart)),
    };
  }
}

/// A small window: warm and glowing once the meter is read this month.
class _Window extends StatelessWidget {
  const new({required this.lit, required this.type});

  final bool lit;
  final String type;

  @override
  Widget build(BuildContext context) {
    final off = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A3C42)
        : const Color(0xFF2A2F38);
    const light = AppColorSchemes.windowLight;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: lit ? 1 : 0),
      duration: Motion.of(context, Motion.long),
      curve: Motion.emphasizedDecelerate,
      builder: (context, t, _) => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Color.lerp(off, light, t),
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            if (t > 0)
              BoxShadow(
                color: light.withValues(alpha: 0.45 * t),
                blurRadius: 14 * t,
              ),
          ],
        ),
        // Window bars.
        child: CustomPaint(
          painter: _BarsPainter(
            Color.lerp(const Color(0x33FFFFFF), const Color(0x55111111), t)!,
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas
      ..drawLine(
        Offset(size.width / 2, 6),
        Offset(size.width / 2, size.height - 6),
        paint,
      )
      ..drawLine(
        Offset(6, size.height / 2),
        Offset(size.width - 6, size.height / 2),
        paint,
      );
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) => oldDelegate.color != color;
}

/// `+12 %` against the interval before: more is shown as a warning.
class _Change extends StatelessWidget {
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
      child: Container(
        key: const Key('month.meter.change'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: up ? scheme.errorContainer : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          l10n.monthChangePercent('${up ? '+' : ''}$text'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: up ? scheme.onErrorContainer : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
