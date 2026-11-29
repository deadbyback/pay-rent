import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Draft, Closed or Paid, styled as in docs/DESIGN.md.
class StatusChip extends StatelessWidget {
  const new(this.status, {super.key});

  final StatementStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.labelMedium;
    final label = context.l10n.statementStatusName(status);
    return switch (status) {
      StatementStatus.draft => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: colors.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: text),
      ),
      StatementStatus.closed => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: text?.copyWith(color: colors.onSecondaryContainer),
        ),
      ),
      StatementStatus.paid => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Symbols.check_circle_rounded, size: 16, color: colors.primary),
          const SizedBox(width: 4),
          Text(label, style: text?.copyWith(color: colors.primary)),
        ],
      ),
    };
  }
}
