import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/entrance.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/widgets/amount_text.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/statements/presentation/widgets/status_chip.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Bills by month, newest first.
class FreshBillsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final periods = ref.watch(billingPeriodsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navBills),
        actions: [
          IconButton(
            key: const Key('bills.report'),
            tooltip: l10n.reportTitle,
            onPressed: () => context.push(AppRoutes.report),
            icon: const Icon(Symbols.bar_chart_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: StateSwitcher(
        child: switch ((property, periods)) {
          (AsyncData(value: null), _) => EmptyState(
            icon: Symbols.receipt_long_rounded,
            title: l10n.billsEmptyTitle,
            message: l10n.billsEmptyBody,
          ),
          (AsyncError(), _) || (_, AsyncError()) => EmptyState(
            icon: Symbols.error_rounded,
            title: l10n.errorGeneric,
          ),
          (_, AsyncData(value: final all)) => switch ([
            for (final period in all)
              (period, ref.watch(statementProvider(period.key)).value),
          ]) {
            final loaded when loaded.any((e) => e.$2 == null) =>
              const SkeletonList(itemCount: 4, itemHeight: 72),
            // A draft with nothing on it (no tariffs yet) is not a bill.
            final loaded
                when loaded.every(
                  (e) => e.$2!.isDraft && e.$2!.lines.isEmpty,
                ) =>
              EmptyState(
                icon: Symbols.receipt_long_rounded,
                title: l10n.statementNoCharges,
                message: l10n.statementNoChargesBody,
                action: FilledButton.icon(
                  key: const Key('bills.setUpTariffs'),
                  onPressed: () => context.push(AppRoutes.tariffs),
                  icon: const Icon(Symbols.add_rounded),
                  label: Text(l10n.tariffsTitle),
                ),
              ),
            final loaded => _BillList([
              for (final (period, s) in loaded)
                if (!s!.isDraft || s.lines.isNotEmpty) period,
            ]),
          },
          _ => const SkeletonList(itemCount: 4, itemHeight: 72),
        },
      ),
    );
  }
}

class _BillList extends StatelessWidget {
  const new(this.list);

  final List<BillingPeriod> list;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.symmetric(vertical: 8),
    itemCount: list.length + 1,
    itemBuilder: (context, index) => Entrance(
      index: index,
      child: index == 0 ? _Summary(list) : _BillTile(list[index - 1]),
    ),
  );
}

/// Paid against billed over the closed months, and how many still need
/// paying. Hidden until a month is closed.
class _Summary extends ConsumerWidget {
  const new(this.periods);

  final List<BillingPeriod> periods;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final closed = [
      for (final period in periods)
        if (ref.watch(statementProvider(period.key)).value case final s?
            when !s.isDraft)
          s,
    ];
    if (closed.isEmpty) return const SizedBox.shrink();
    final money = MoneyFormat(l10n.localeName);
    final billed = Money.sum([for (final s in closed) s.total]);
    final paid = Money.sum([
      for (final s in closed)
        // An overpayment does not cover another month's debt.
        if (s.paidTotal > s.total) s.total else s.paidTotal,
    ]);
    final due = closed.where((s) => s.needsPayment).length;
    final share = billed.minor <= 0 ? 1.0 : paid.minor / billed.minor;
    final colors = theme.colorScheme;
    return Card(
      key: const Key('bills.summary'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      color: colors.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.billsSummaryTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.statementPaidOf(money.format(paid), money.format(billed)),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: share.clamp(0, 1),
              minHeight: 8,
              color: due > 0 ? colors.error : colors.onPrimaryContainer,
              backgroundColor: colors.onPrimaryContainer.withValues(
                alpha: 0.16,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.billsSummaryAttention(due),
              key: const Key('bills.summary.attention'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: due > 0 ? colors.error : colors.onPrimaryContainer,
                fontWeight: due > 0 ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillTile extends ConsumerWidget {
  const new(this.period);

  final BillingPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final statement = ref.watch(statementProvider(period.key)).value;
    final missing = statement?.lines.where((l) => l.issue != null).length ?? 0;
    final money = MoneyFormat(l10n.localeName);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: Key('bills.${period.key}'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.bill(period.key)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.periodName(period),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (statement != null) StatusChip(statement),
                ],
              ),
              if (statement != null) ...[
                const SizedBox(height: 6),
                AmountText(
                  money.format(statement.total),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w300,
                    letterSpacing: -0.8,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (statement.isDraft && missing > 0)
                  Text(
                    l10n.statementLinesMissing(missing),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (statement.needsPayment)
                  Text(
                    l10n.statementLeftToPay(money.format(statement.balance)),
                    key: Key('bills.${period.key}.balance'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (!statement.isDraft) ...[
                  const SizedBox(height: 10),
                  PaymentBar(statement, height: 4),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
