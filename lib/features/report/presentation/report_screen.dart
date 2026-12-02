import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/readings/presentation/widgets/usage_chart.dart';
import 'package:pay_rent/features/report/domain/report.dart';
import 'package:pay_rent/features/report/presentation/report_charts.dart';
import 'package:pay_rent/features/report/presentation/report_providers.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Spending over 6, 12 or 24 months or all time: totals, months by
/// service, shares, data completeness and usage per meter.
class ReportScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  /// Months shown; 0 for all time.
  int _months = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final report = ref.watch(reportProvider(_months));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SegmentedButton<int>(
            key: const Key('report.range'),
            showSelectedIcon: false,
            segments: [
              for (final m in const [6, 12, 24])
                ButtonSegment(value: m, label: Text(l10n.reportRangeMonths(m))),
              ButtonSegment(value: 0, label: Text(l10n.reportRangeAll)),
            ],
            selected: {_months},
            onSelectionChanged: (s) => setState(() => _months = s.single),
          ),
          const SizedBox(height: 16),
          ...switch (report) {
            AsyncData(value: final r) when r.maxMonth == null => [
              EmptyState(
                icon: Symbols.bar_chart_rounded,
                title: l10n.reportEmpty,
              ),
            ],
            AsyncData(value: final r) => _content(context, r),
            AsyncError() => [
              EmptyState(icon: Symbols.error_rounded, title: l10n.errorGeneric),
            ],
            _ => const [SizedBox.shrink()],
          },
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, Report report) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = MoneyFormat(l10n.localeName);
    final colors = _ServiceColors.of(context, report, ref);
    final short = DateFormat.MMM(l10n.localeName);
    final title = theme.textTheme.titleMedium;
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Tile(
              key: const Key('report.total'),
              label: l10n.reportTotal,
              value: money.format(report.total),
            ),
            const SizedBox(width: 8),
            _Tile(
              key: const Key('report.average'),
              label: l10n.reportAverage,
              value: money.format(report.average),
            ),
            const SizedBox(width: 8),
            _Tile(
              key: const Key('report.max'),
              label: l10n.reportMax,
              value: money.format(report.maxMonth!.total),
              note: l10n.periodName(report.maxMonth!.period),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(l10n.reportByMonth, style: title),
      const SizedBox(height: 12),
      MonthBarsChart(
        key: const Key('report.months'),
        semanticLabel: [
          for (final m in report.months)
            '${l10n.periodName(m.period)}: ${money.format(m.total)}',
        ].join(', '),
        average: _units(report.average),
        bars: [
          for (final m in report.months)
            StackedBar(
              label: short.format(m.period.start),
              parts: [
                for (final service in report.services.reversed)
                  if (m.services[service] case final amount?)
                    (_units(amount), colors.of(service)),
              ],
            ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        l10n.reportAverageLine(money.format(report.average)),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 24),
      Text(l10n.reportShares, style: title),
      const SizedBox(height: 8),
      for (final share in report.shares)
        _ShareRow(
          share: share,
          color: colors.of(share.service),
          amount: money.format(share.amount),
        ),
      const SizedBox(height: 24),
      Text(l10n.reportData, style: title),
      const SizedBox(height: 12),
      _DataStrip(months: report.months),
      ..._usage(context),
    ];
  }

  /// Small usage charts of the meters in service.
  List<Widget> _usage(BuildContext context) {
    final l10n = context.l10n;
    final meters = [
      for (final m in ref.watch(allMetersProvider).value ?? const <Meter>[])
        if (!m.isReplaced) m,
    ];
    final readings = ref.watch(propertyReadingsProvider).value ?? const {};
    final utility = Theme.of(context).extension<UtilityColors>()!;
    final charts = [
      for (final meter in meters)
        if (usageHistory(meter, readings[meter.id] ?? const [])
            case final history when history.length > 1)
          (meter, history),
    ];
    if (charts.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      Text(l10n.reportUsage, style: Theme.of(context).textTheme.titleMedium),
      for (final (meter, history) in charts) ...[
        const SizedBox(height: 12),
        Text(
          '${l10n.meterTypeName(meter.type)} · ${l10n.unitLabel(meter.unit)}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 4),
        UsageChart(
          key: Key('report.usage.${meter.id}'),
          history: history,
          color: meter.type.palette(utility).accent,
          maxBars: _months == 0 ? 24 : _months,
        ),
      ],
    ];
  }

  static double _units(Money m) => m.minor / 100;
}

/// Colors per service: a metered one takes its utility's color, the rest
/// take the theme's own in turn.
class _ServiceColors {
  new(this._colors);

  factory of(BuildContext context, Report report, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final utility = theme.extension<UtilityColors>()!;
    final meters = {
      for (final m in ref.watch(allMetersProvider).value ?? const <Meter>[])
        m.id: m,
    };
    final others = [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
      scheme.outline,
      scheme.primaryFixedDim,
      scheme.tertiaryFixedDim,
    ];
    var next = 0;
    return _ServiceColors({
      for (final service in report.services)
        service: switch (meters[report.serviceMeters[service]]) {
          final meter? => meter.type.palette(utility).accent,
          null => others[next++ % others.length],
        },
    });
  }

  final Map<String, Color> _colors;

  Color of(String service) => _colors[service] ?? Colors.grey;
}

class _Tile extends StatelessWidget {
  const new({required this.label, required this.value, this.note, super.key});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: muted),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (note != null)
              Text(
                note!,
                style: muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const new({required this.share, required this.color, required this.amount});

  final ServiceShare share;
  final Color color;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = NumberFormat.percentPattern(context.l10n.localeName)
        .format(share.share);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(share.service)),
              Text(
                '$amount · $percent',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share.share,
              minHeight: 6,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
            ),
          ),
        ],
      ),
    );
  }
}

/// A cell per month: complete, estimated or without a bill.
class _DataStrip extends StatelessWidget {
  const new({required this.months});

  final List<ReportMonth> months;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Color color(MonthData data) => switch (data) {
      MonthData.complete => scheme.primary,
      MonthData.partial => scheme.primary.withValues(alpha: 0.35),
      MonthData.empty => scheme.surfaceContainerHighest,
    };
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    Widget legend(MonthData data, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color(data),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: muted),
      ],
    );
    return Column(
      key: const Key('report.data'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final m in months)
              Expanded(
                child: Tooltip(
                  message: l10n.periodName(m.period),
                  child: Container(
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: color(m.data),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            legend(MonthData.complete, l10n.reportDataComplete),
            legend(MonthData.partial, l10n.reportDataPartial),
            legend(MonthData.empty, l10n.reportDataEmpty),
          ],
        ),
      ],
    );
  }
}
