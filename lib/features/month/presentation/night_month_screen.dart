import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/night/night_banner.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/core/widgets/night/night_meter_row.dart';
import 'package:pay_rent/core/widgets/night/night_plate.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/month/presentation/fresh_month_screen.dart';
import 'package:pay_rent/features/month/presentation/month_providers.dart';
import 'package:pay_rent/features/month/presentation/widgets/month_plates.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/presentation/reading_labels.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Home tab in the "Night" design: the plate with what is left to pay and
/// the readings progress, then the month's meters as rows. A tapped row
/// opens its drum and actions; one row is open at a time.
class NightMonthScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NightMonthScreen> createState() => _NightMonthScreenState();
}

class _NightMonthScreenState extends ConsumerState<NightMonthScreen> {
  /// The month shown; `null` follows the current month.
  BillingPeriod? _selected;

  /// The meter whose row is open.
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final current = ref.watch(currentPeriodProvider);
    final periods = ref.watch(billingPeriodsProvider).value ?? [current];
    final period = _selected ?? current;
    final statement = ref.watch(statementProvider(period.key));

    void select(BillingPeriod value) => setState(() {
      _selected = value;
      _open = null;
    });

    return Scaffold(
      appBar: AppBar(title: Text(property.value?.name ?? l10n.navMonth)),
      body: StateSwitcher(
        child: switch ((property, statement)) {
          (AsyncData(value: null), _) => EmptyState(
            icon: Symbols.home_rounded,
            title: l10n.monthEmptyTitle,
            message: l10n.monthEmptyBody,
            action: NightButton(
              key: const Key('month.addProperty'),
              label: l10n.propertyAdd,
              icon: Symbols.add_home_rounded,
              onPressed: () => context.push(AppRoutes.onboarding),
            ),
          ),
          (AsyncError(), _) || (_, AsyncError()) => EmptyState(
            icon: Symbols.error_rounded,
            title: l10n.errorGeneric,
          ),
          (_, AsyncData(value: final s?)) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              MonthPeriodSwitcher(
                period: period,
                onPrevious: periods.last.isBefore(period)
                    ? () => select(period.previous)
                    : null,
                onNext: period.isBefore(current)
                    ? () => select(period.next)
                    : null,
              ),
              const SizedBox(height: 12),
              if (s.lines.isEmpty)
                const MonthNoCharges()
              else ...[
                _Plate(
                  statement: s,
                  period: period,
                  current: period == current,
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    key: const Key('month.openBill'),
                    onPressed: () => context.push(AppRoutes.bill(period.key)),
                    icon: const Icon(Symbols.receipt_long_rounded),
                    label: Text(l10n.monthOpenBill),
                  ),
                ),
                _Meters(
                  statement: s,
                  period: period,
                  current: period == current,
                  open: _open,
                  onToggle: (id) =>
                      setState(() => _open = _open == id ? null : id),
                ),
              ],
            ],
          ),
          _ => const SkeletonList(header: true, itemCount: 2, itemHeight: 64),
        },
      ),
    );
  }
}

/// What is left to pay, and how far the readings are.
class _Plate extends ConsumerWidget {
  const new({
    required this.statement,
    required this.period,
    required this.current,
  });

  final Statement statement;
  final BillingPeriod period;
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = MoneyFormat(l10n.localeName);
    final round = ref.watch(meterRoundOfProvider(period.key)).value;
    final state = statement.paymentState;
    final status = switch (state) {
      null => l10n.statementStatusDraft,
      PaymentState.paid => l10n.statementStatusPaid,
      _ => l10n.statementStatusClosed,
    };
    // The plate shows the remainder; a bill paid in full shows zero.
    final left = state == null || state == PaymentState.overpaid
        ? statement.total
        : statement.balance;
    final days = current ? _daysLeft(ref) : null;
    final details = [
      if (state != null && !statement.paidTotal.isZero)
        l10n.statementPaidOf(
          money.format(statement.paidTotal),
          money.format(statement.total),
        ),
      if (days != null) l10n.monthDaysLeftLabel(days),
    ];
    return Stack(
      children: [
        NightPlate(
          key: const Key('statement.total'),
          label: '${l10n.periodName(period)} · $status',
          amount: money.format(left),
          details: details.isEmpty ? null : details.join('\n'),
          progressCaption: round == null || round.total == 0
              ? null
              : round.isComplete
              ? l10n.monthRoundDone
              : l10n.monthReadCount(round.done, round.total),
          segmentsDone: round?.done ?? 0,
          segmentsTotal: round?.total ?? 0,
        ),
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(AppRoutes.bill(period.key)),
            ),
          ),
        ),
      ],
    );
  }

  int _daysLeft(WidgetRef ref) {
    final today = ref.watch(clockProvider).now();
    final round = ref.watch(meterRoundOfProvider(period.key)).value;
    final statuses = [
      for (final item in round?.meters ?? const <MeterMonth>[])
        if (item.meter.supplier != null)
          ref.watch(submissionStatusProvider(item.meter.id)).value,
    ];
    return daysToSubmit(today: today, period: period, statuses: statuses);
  }
}

class _Meters extends ConsumerWidget {
  const new({
    required this.statement,
    required this.period,
    required this.current,
    required this.open,
    required this.onToggle,
  });

  final Statement statement;
  final BillingPeriod period;
  final bool current;
  final String? open;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = ref.watch(meterRoundOfProvider(period.key)).value;
    if (round == null || round.total == 0) return const SizedBox.shrink();
    // The meters still to read come first.
    final items = [
      ...round.meters.where((m) => !m.isRead),
      ...round.meters.where((m) => m.isRead),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          _MeterItem(
            item: item,
            statement: statement,
            period: period,
            current: current,
            expanded: open == item.meter.id,
            onTap: () => onToggle(item.meter.id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _MeterItem extends ConsumerWidget {
  const new({
    required this.item,
    required this.statement,
    required this.period,
    required this.current,
    required this.expanded,
    required this.onTap,
  });

  final MeterMonth item;
  final Statement statement;
  final BillingPeriod period;
  final bool current;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final meter = item.meter;
    final unit = l10n.unitLabel(meter.unit);
    final colors = Theme.of(context).extension<UtilityColors>()!;
    final reading = item.reading;
    final status = reading != null && current && meter.supplier != null
        ? ref.watch(submissionStatusProvider(meter.id)).value
        : null;
    final lines = statement.lines.where((l) => l.meterId == meter.id);
    final cost = Money.sum([for (final line in lines) ?line.total]);
    final subtitle = switch (reading) {
      null => l10n.monthMeterUnread(
        DateFormat.LLLL(locale).format(period.start),
      ),
      final r => [
        '${_value(r, locale)} $unit',
        if (status != null) ReadMeterPlate.submissionText(l10n, status, locale),
      ].join(' · '),
    };
    final usage = item.usage?.total;
    return NightMeterRow(
      key: Key('month.meter.${meter.id}'),
      icon: meter.type.icon,
      iconColor: meter.type.palette(colors).accent,
      title: l10n.meterTypeName(meter.type),
      subtitle: subtitle,
      // An unread meter has no cost yet; "0" would read as free.
      amount: reading == null || lines.isEmpty
          ? null
          : MoneyFormat(locale).format(cost),
      delta: usage == null ? null : '${formatUsage(usage, locale)} $unit',
      anomaly: item.anomaly != null,
      anomalyLabel: item.anomaly == null
          ? null
          : l10n.monthAnomaly(item.anomaly!),
      expanded: expanded,
      onTap: onTap,
      child: reading == null
          ? _UnreadActions(item: item)
          : _ReadActions(item: item),
    );
  }
}

String _value(Reading reading, String locale) => [
  formatDecimal(reading.value, locale),
  if (reading.valueNight case final night?) formatDecimal(night, locale),
].join(' / ');

/// A meter read this month: its drum and a way to change the reading.
class _ReadActions extends StatelessWidget {
  const new({required this.item});

  final MeterMonth item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meter = item.meter;
    final reading = item.reading!;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MeterDrum(
                value: reading.value,
                digits: meter.digits,
                fractionDigits: meter.fractionDigits,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        NightButton(
          key: Key('month.edit.${meter.id}'),
          label: l10n.monthEditReading,
          kind: NightButtonKind.secondary,
          medium: true,
          onPressed: () =>
              context.push(AppRoutes.readingEdit(meter.id, reading.id)),
        ),
      ],
    );
    final anomaly = item.anomaly;
    if (anomaly == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NightBanner(
          key: Key('month.anomaly.${meter.id}'),
          kind: NightBannerKind.due,
          message: l10n.monthAnomalyCheck(l10n.monthAnomaly(anomaly)),
        ),
        const SizedBox(height: 12),
        row,
      ],
    );
  }
}

/// A meter not read yet: the last reading dimmed, then the two ways to take
/// the new one.
class _UnreadActions extends ConsumerWidget {
  const new({required this.item});

  final MeterMonth item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final meter = item.meter;
    final readings = ref.watch(meterReadingsProvider(meter.id)).value;
    // Before the first reading the meter's starting value is the last one.
    final last = readings == null || readings.isEmpty
        ? meter.initialValue
        : readings.reduce((a, b) => a.takenAt.isAfter(b.takenAt) ? a : b).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...[
          Text(
            l10n.monthPreviousReading,
            style: Theme.of(context).textTheme.bodySmall!
                .copyWith(color: NightTokens.textMuted),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Opacity(
              opacity: 0.5,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: MeterDrum(
                  value: last,
                  digits: meter.digits,
                  fractionDigits: meter.fractionDigits,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            NightButton(
              key: Key('month.scan.${meter.id}'),
              label: l10n.monthTakeReading,
              icon: Symbols.photo_camera_rounded,
              medium: true,
              onPressed: () =>
                  context.push(AppRoutes.readingNew(meter.id, scan: true)),
            ),
            NightButton(
              key: Key('month.missing.${meter.id}'),
              label: l10n.monthEnterManually,
              kind: NightButtonKind.secondary,
              medium: true,
              onPressed: () => context.push(AppRoutes.readingNew(meter.id)),
            ),
          ],
        ),
      ],
    );
  }
}
