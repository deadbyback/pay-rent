import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/statements/presentation/widgets/total_card.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Home tab: a month of the current property, the current one first.
class MonthScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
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
              _PeriodSwitcher(
                period: period,
                onPrevious: periods.last.isBefore(period)
                    ? () => setState(() => _selected = period.previous)
                    : null,
                onNext: period.isBefore(current)
                    ? () => setState(() => _selected = period.next)
                    : null,
              ),
              const SizedBox(height: 8),
              if (s.lines.isEmpty)
                _NoCharges()
              else ...[
                TotalCard(
                  statement: s,
                  onTap: () => context.push(AppRoutes.bill(period.key)),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    key: const Key('month.openBill'),
                    onPressed: () => context.push(AppRoutes.bill(period.key)),
                    icon: const Icon(Symbols.receipt_long_rounded),
                    label: Text(l10n.monthOpenBill),
                  ),
                ),
                _MissingReadings(statement: s),
              ],
            ],
          ),
          _ => const SkeletonList(header: true, itemCount: 2, itemHeight: 64),
        },
      ),
    );
  }
}

class _PeriodSwitcher extends StatelessWidget {
  const new({required this.period, this.onPrevious, this.onNext});

  final BillingPeriod period;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        IconButton(
          key: const Key('month.previous'),
          tooltip: l10n.monthPrevious,
          onPressed: onPrevious,
          icon: const Icon(Symbols.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            l10n.periodName(period),
            key: const Key('month.period'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          key: const Key('month.next'),
          tooltip: l10n.monthNext,
          onPressed: onNext,
          icon: const Icon(Symbols.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _NoCharges extends StatelessWidget {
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

/// Meters whose reading this month is still missing, each with its own
/// Enter button.
class _MissingReadings extends ConsumerWidget {
  const new({required this.statement});

  final Statement statement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final meters = {
      for (final m in ref.watch(allMetersProvider).value ?? const <Meter>[])
        m.id: m,
    };
    final missing = <Meter>[
      for (final id in {
        for (final line in statement.lines)
          if (line.issue == LineIssue.missingReading) ?line.meterId,
      })
        ?meters[id],
    ];
    if (missing.isEmpty || !statement.isDraft) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          l10n.monthReadingsDue,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final meter in missing)
          ListTile(
            key: Key('month.missing.${meter.id}'),
            contentPadding: EdgeInsets.zero,
            leading: UtilityIcon(meter.type),
            title: Text(l10n.meterTypeName(meter.type)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: Key('month.scan.${meter.id}'),
                  tooltip: l10n.scanMeter,
                  onPressed: () =>
                      context.push(AppRoutes.readingNew(meter.id, scan: true)),
                  icon: const Icon(Symbols.document_scanner_rounded),
                ),
                FilledButton.tonal(
                  onPressed: () => context.push(AppRoutes.readingNew(meter.id)),
                  child: Text(l10n.statementEnterReading),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
