import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/widgets/status_chip.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// The month total on `primaryContainer`, with its status (docs/DESIGN.md).
class TotalCard extends StatelessWidget {
  const new({required this.statement, this.onTap, super.key});

  final Statement statement;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final missing = statement.lines.where((l) => l.issue != null).length;
    final estimate = statement.isDraft && missing > 0;
    final dates = DateFormat.yMMMd(l10n.localeName);
    final money = MoneyFormat(l10n.localeName);
    final note = switch (statement) {
      Statement(paidAt: final at?, paid: final paid?) => l10n.statementPaidOn(
        money.format(paid),
        dates.format(at),
      ),
      _ when missing > 0 => l10n.statementLinesMissing(missing),
      Statement(closedAt: final at?) => l10n.statementClosedOn(
        dates.format(at.toLocal()),
      ),
      _ => null,
    };
    final onContainer = colors.onPrimaryContainer;
    return Card(
      key: const Key('statement.total'),
      color: colors.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      estimate ? l10n.statementEstimate : l10n.statementTotal,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: onContainer,
                      ),
                    ),
                  ),
                  StatusChip(statement.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                money.format(statement.total),
                key: const Key('statement.totalAmount'),
                style: context.appTextStyles.amountDisplay.copyWith(
                  color: onContainer,
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: 4),
                Text(
                  note,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onContainer,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
