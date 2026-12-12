import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/entrance.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/core/widgets/night/night_plate.dart';
import 'package:pay_rent/core/widgets/night/night_status_chip.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Bills by month, newest first, in the "Night" design: a plate with what
/// is left to pay over the closed months, then one card per month.
class NightBillsScreen extends ConsumerWidget {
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
                action: NightButton(
                  key: const Key('bills.setUpTariffs'),
                  label: l10n.tariffsTitle,
                  icon: Symbols.add_rounded,
                  onPressed: () => context.push(AppRoutes.tariffs),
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
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
    itemCount: list.length + 1,
    itemBuilder: (context, index) => Entrance(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: index == 0 ? _Summary(list) : _BillCard(list[index - 1]),
      ),
    ),
  );
}

/// What is left to pay over the closed months and how many bills still
/// need paying. Hidden until a month is closed.
class _Summary extends ConsumerWidget {
  const new(this.periods);

  final List<BillingPeriod> periods;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
    return NightPlate(
      key: const Key('bills.summary'),
      label: l10n.billsSummaryTitle,
      amount: money.format(billed - paid),
      details: [
        l10n.statementPaidOf(money.format(paid), money.format(billed)),
        l10n.billsSummaryAttention(due),
      ].join('\n'),
    );
  }
}

class _BillCard extends ConsumerWidget {
  const new(this.period);

  final BillingPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final night = context.night;
    final text = Theme.of(context).textTheme;
    final statement = ref.watch(statementProvider(period.key)).value;
    final missing = statement?.lines.where((l) => l.issue != null).length ?? 0;
    final money = MoneyFormat(l10n.localeName);
    final radius = BorderRadius.circular(20);
    return DecoratedBox(
      key: Key('bills.${period.key}'),
      decoration: BoxDecoration(
        color: night.surface,
        borderRadius: radius,
        border: Border.all(color: night.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => context.push(AppRoutes.bill(period.key)),
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.periodName(period),
                        style: text.titleMedium!.copyWith(
                          color: NightTokens.text,
                        ),
                      ),
                    ),
                    if (statement != null) NightBillStatus(statement),
                  ],
                ),
                if (statement != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    money.format(statement.total),
                    style: context.appTextStyles.amountRow.copyWith(
                      color: NightTokens.text,
                    ),
                  ),
                  if (statement.isDraft && missing > 0)
                    Text(
                      l10n.statementLinesMissing(missing),
                      style: text.bodySmall!.copyWith(
                        color: NightTokens.textMuted,
                      ),
                    ),
                  if (statement.needsPayment)
                    Text(
                      l10n.statementLeftToPay(money.format(statement.balance)),
                      key: Key('bills.${period.key}.balance'),
                      style: text.bodySmall!.copyWith(
                        color: night.due,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (!statement.isDraft) ...[
                    const SizedBox(height: 10),
                    _PaidBar(statement),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draft, or where a closed bill stands. A word and an icon, always.
class NightBillStatus extends StatelessWidget {
  const new(this.statement, {super.key});

  final Statement statement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = statement.paymentState;
    if (state == null) {
      return NightStatusChip(
        label: l10n.statementStatusDraft,
        status: NightStatus.muted,
        icon: Symbols.edit_note_rounded,
      );
    }
    final (status, icon) = switch (state) {
      PaymentState.unpaid => (NightStatus.muted, Symbols.schedule_rounded),
      PaymentState.underpaid => (NightStatus.due, Symbols.timelapse_rounded),
      PaymentState.paid => (NightStatus.plus, Symbols.check_circle_rounded),
      PaymentState.overpaid => (NightStatus.plus, Symbols.add_circle_rounded),
    };
    return NightStatusChip(
      key: Key('statement.payment.${state.name}'),
      label: l10n.paymentStateName(state),
      status: status,
      icon: icon,
    );
  }
}

/// Paid share of a closed bill. The remainder is also said in words above.
class _PaidBar extends StatelessWidget {
  const new(this.statement);

  final Statement statement;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: statement.paidShare.clamp(0, 1),
          minHeight: 4,
          color: statement.needsPayment ? night.due : night.plus,
          backgroundColor: night.surfaceHigh,
        ),
      ),
    );
  }
}
