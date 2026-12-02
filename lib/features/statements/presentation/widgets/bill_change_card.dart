import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/features/statements/domain/bill_change.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// "Why the bill changed": the difference with the month before, split
/// into usage, tariff, fixed charges, added or removed charges and
/// adjustments.
class BillChangeCard extends StatelessWidget {
  const new({required this.change, super.key});

  final BillChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final money = MoneyFormat(l10n.localeName);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    String signed(Money m) => '${m.isNegative ? '' : '+'}${money.format(m)}';
    Color tone(Money m) => m.isNegative
        ? scheme.primary
        : m.isZero
        ? scheme.onSurfaceVariant
        : scheme.error;

    return Card.outlined(
      key: const Key('bill.change'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Symbols.compare_arrows_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.billChangeTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  change.difference.isZero
                      ? l10n.billChangeNone
                      : signed(change.difference),
                  key: const Key('bill.change.total'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: tone(change.difference),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            for (final MapEntry(key: cause, value: share)
                in change.causes.entries)
              Padding(
                key: Key('bill.change.${cause.name}'),
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 36),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _causeName(l10n, cause),
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(share.mainLine, style: muted),
                        ],
                      ),
                    ),
                    Text(
                      signed(share.amount),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tone(share.amount),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            if (change.incomplete) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 36),
                child: Text(l10n.billChangeIncomplete, style: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _causeName(AppLocalizations l10n, ChangeCause cause) =>
      switch (cause) {
        ChangeCause.usage => l10n.billChangeUsage,
        ChangeCause.tariff => l10n.billChangeTariff,
        ChangeCause.fixed => l10n.billChangeFixed,
        ChangeCause.added => l10n.billChangeAdded,
        ChangeCause.removed => l10n.billChangeRemoved,
        ChangeCause.adjustments => l10n.billChangeAdjustments,
      };
}
