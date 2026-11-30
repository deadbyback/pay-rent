import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/motion.dart';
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
    final state = statement.paymentState;
    final note = switch (statement) {
      _ when missing > 0 => l10n.statementLinesMissing(missing),
      Statement(paidAt: final at?) => l10n.statementLastPayment(
        dates.format(at),
      ),
      Statement(closedAt: final at?) => l10n.statementClosedOn(
        dates.format(at.toLocal()),
      ),
      _ => null,
    };
    final balance = switch (state) {
      PaymentState.unpaid || PaymentState.underpaid => l10n.statementLeftToPay(
        money.format(statement.balance),
      ),
      PaymentState.overpaid => l10n.statementOverpaidBy(
        money.format(-statement.balance),
      ),
      _ => null,
    };
    final onContainer = colors.onPrimaryContainer;
    final body = theme.textTheme.bodyMedium?.copyWith(color: onContainer);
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
                  StatusChip(statement),
                ],
              ),
              const SizedBox(height: 8),
              // Counts to the new total when it changes, for example after
              // a new reading; the first total shows as is.
              TweenAnimationBuilder<double>(
                tween: Tween(end: statement.total.minor.toDouble()),
                duration: Motion.of(context, Motion.extraLong),
                curve: Motion.emphasizedDecelerate,
                builder: (context, minor, _) => Text(
                  money.format(Money.minor(minor.round())),
                  key: const Key('statement.totalAmount'),
                  style: context.appTextStyles.amountDisplay.copyWith(
                    color: onContainer,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (state != null) ...[
                const SizedBox(height: 12),
                PaymentBar(
                  statement,
                  key: const Key('statement.paymentBar'),
                  track: onContainer.withValues(alpha: 0.16),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.statementPaidOf(
                    money.format(statement.paidTotal),
                    money.format(statement.total),
                  ),
                  key: const Key('statement.paidOf'),
                  style: body,
                ),
                if (balance != null)
                  Text(
                    balance,
                    key: const Key('statement.balance'),
                    style: body?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: state == PaymentState.overpaid
                          ? onContainer
                          : colors.error,
                    ),
                  ),
              ],
              if (note != null) ...[
                const SizedBox(height: 4),
                Text(note, style: body),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
