import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/month/presentation/month_providers.dart';
import 'package:pay_rent/features/month/presentation/widgets/month_plates.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/statements/presentation/widgets/fresh_total_card.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Home tab: a month of the current property, the current one first.
class FreshMonthScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FreshMonthScreen> createState() => _FreshMonthScreenState();
}

class _FreshMonthScreenState extends ConsumerState<FreshMonthScreen> {
  /// The month shown; `null` follows the current month.
  BillingPeriod? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final current = ref.watch(currentPeriodProvider);
    final periods = ref.watch(billingPeriodsProvider).value ?? [current];
    final period = _selected ?? current;
    final statement = ref.watch(statementProvider(period.key));

    return Scaffold(
      appBar: AppBar(title: Text(property.value?.name ?? l10n.navMonth)),
      body: StateSwitcher(
        child: switch ((property, statement)) {
          (AsyncData(value: null), _) => EmptyState(
            icon: Symbols.home_rounded,
            title: l10n.monthEmptyTitle,
            message: l10n.monthEmptyBody,
            action: FilledButton.icon(
              key: const Key('month.addProperty'),
              onPressed: () => context.push(AppRoutes.onboarding),
              icon: const Icon(Symbols.add_home_rounded),
              label: Text(l10n.propertyAdd),
            ),
          ),
          (AsyncError(), _) || (_, AsyncError()) => EmptyState(
            icon: Symbols.error_rounded,
            title: l10n.errorGeneric,
          ),
          (_, AsyncData(value: final s?)) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              MonthPeriodSwitcher(
                period: period,
                onPrevious: periods.last.isBefore(period)
                    ? () => setState(() => _selected = period.previous)
                    : null,
                onNext: period.isBefore(current)
                    ? () => setState(() => _selected = period.next)
                    : null,
              ),
              const SizedBox(height: 12),
              if (s.lines.isEmpty)
                const MonthNoCharges()
              else ...[
                _TotalPlate(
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
                _Round(period: period, current: period == current),
              ],
            ],
          ),
          _ => const SkeletonList(header: true, itemCount: 2, itemHeight: 64),
        },
      ),
    );
  }
}

/// The month name, big and heavy, with arrows to the months around it.
class MonthPeriodSwitcher extends StatelessWidget {
  const new({required this.period, this.onPrevious, this.onNext, super.key});

  final BillingPeriod period;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = DateFormat.LLLL(l10n.localeName).format(period.start);
    final name = month.isEmpty
        ? month
        : month[0].toUpperCase() + month.substring(1);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              label: l10n.periodName(period),
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  text: name,
                  children: [
                    TextSpan(
                      text: ' ${period.year}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                key: const Key('month.period'),
                style: context.appTextStyles.pageTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
            ),
          ),
          IconButton.filledTonal(
            key: const Key('month.previous'),
            tooltip: l10n.monthPrevious,
            onPressed: onPrevious,
            icon: const Icon(Symbols.chevron_left_rounded),
          ),
          IconButton.filledTonal(
            key: const Key('month.next'),
            tooltip: l10n.monthNext,
            onPressed: onNext,
            icon: const Icon(Symbols.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// The total on the accent plate; this month with the countdown to
/// submitting readings.
class _TotalPlate extends ConsumerWidget {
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
    void open() => context.push(AppRoutes.bill(period.key));
    if (!current) return FreshTotalCard(statement: statement, onTap: open);
    final today = ref.watch(clockProvider).now();
    final round = ref.watch(meterRoundOfProvider(period.key)).value;
    final statuses = [
      for (final item in round?.meters ?? const <MeterMonth>[])
        if (item.meter.supplier != null)
          ref.watch(submissionStatusProvider(item.meter.id)).value,
    ];
    final days = daysToSubmit(today: today, period: period, statuses: statuses);
    return FreshTotalCard(
      statement: statement,
      onTap: open,
      corner: CountdownDrum(days: days),
      footer: DaysStrip(period: period, today: today, due: today.day + days),
    );
  }
}

class MonthNoCharges extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: EmptyState(
        icon: Symbols.receipt_long_rounded,
        title: l10n.statementNoCharges,
        message: l10n.statementNoChargesBody,
        action: FilledButton.icon(
          key: const Key('month.setUpTariffs'),
          onPressed: () => context.push(AppRoutes.tariffs),
          icon: const Icon(Symbols.add_rounded),
          label: Text(l10n.tariffsTitle),
        ),
      ),
    );
  }
}

/// The month's meter round: progress, then the meters not read on dark
/// plates and the ones read on small plates with a lit window.
class _Round extends ConsumerWidget {
  const new({required this.period, required this.current});

  final BillingPeriod period;
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = ref.watch(meterRoundOfProvider(period.key)).value;
    if (round == null || round.total == 0) return const SizedBox.shrink();
    final unread = round.meters.where((m) => !m.isRead).toList();
    final read = round.meters.where((m) => m.isRead).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        RoundStrip(round: round),
        const SizedBox(height: 12),
        for (final item in unread) ...[
          UnreadMeterPlate(item: item, period: period),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < read.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ReadMeterPlate(item: read[i], current: current),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < read.length
                      ? ReadMeterPlate(item: read[i + 1], current: current)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
