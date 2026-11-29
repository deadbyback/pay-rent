import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/statements/presentation/widgets/status_chip.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Bills by month, newest first.
class BillsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final periods = ref.watch(billingPeriodsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navBills)),
      body: switch ((property, periods)) {
        (AsyncData(value: null), _) => EmptyState(
          icon: Symbols.receipt_long_rounded,
          title: l10n.billsEmptyTitle,
          message: l10n.billsEmptyBody,
        ),
        (AsyncError(), _) || (_, AsyncError()) => EmptyState(
          icon: Symbols.error_rounded,
          title: l10n.errorGeneric,
        ),
        (_, AsyncData(value: final list)) => ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: list.length,
          itemBuilder: (context, index) => _BillTile(list[index]),
        ),
        _ => const SizedBox.shrink(),
      },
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
    return ListTile(
      key: Key('bills.${period.key}'),
      title: Text(l10n.periodName(period)),
      subtitle: statement == null
          ? null
          : Row(
              children: [
                StatusChip(statement.status),
                if (statement.isDraft && missing > 0) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.statementLinesMissing(missing),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
      trailing: statement == null
          ? null
          : Text(
              MoneyFormat(l10n.localeName).format(statement.total),
              style: context.appTextStyles.amountRow,
            ),
      onTap: () => context.push(AppRoutes.bill(period.key)),
    );
  }
}
