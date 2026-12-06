import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_design.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Draft, or how much of a closed bill is paid (docs/DESIGN.md).
class StatusChip extends StatelessWidget {
  const new(this.statement, {this.draftColor, super.key});

  final Statement statement;

  /// Outline and text of the draft chip; the theme's colors by default.
  final Color? draftColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Pills in the new design, rounded rectangles in the classic one.
    final fresh = context.isFreshDesign;
    final text = Theme.of(context).textTheme.labelMedium;
    final l10n = context.l10n;
    final state = statement.paymentState;
    if (state == null) {
      return Container(
        padding: fresh
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: draftColor ?? colors.outline),
          borderRadius: BorderRadius.circular(fresh ? 999 : 8),
        ),
        child: Text(
          l10n.statementStatusDraft,
          style: text?.copyWith(color: draftColor),
        ),
      );
    }
    final (icon, background, foreground) = switch (state) {
      PaymentState.unpaid => (
        Symbols.error_rounded,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      PaymentState.underpaid => (
        Symbols.timelapse_rounded,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      PaymentState.paid => (
        Symbols.check_circle_rounded,
        colors.primary,
        colors.onPrimary,
      ),
      PaymentState.overpaid => (
        Symbols.add_circle_rounded,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
    };
    // The color eases over when a payment changes the state.
    return AnimatedContainer(
      key: Key('statement.payment.${state.name}'),
      duration: Motion.of(context, Motion.medium),
      curve: Motion.standard,
      padding: fresh
          ? const EdgeInsets.fromLTRB(8, 4, 10, 4)
          : const EdgeInsets.fromLTRB(6, 2, 8, 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(fresh ? 999 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground, fill: 1),
          const SizedBox(width: 4),
          Text(
            l10n.paymentStateName(state),
            style: text?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// Paid share of a closed bill as a bar: the error color while something
/// is left to pay.
class PaymentBar extends StatelessWidget {
  const new(
    this.statement, {
    this.height = 8,
    this.track,
    this.paidColor,
    super.key,
  });

  final Statement statement;
  final double height;
  final Color? track;

  /// Fill once nothing is left to pay; the theme's ink by default.
  final Color? paidColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (statement.paymentState) {
      PaymentState.unpaid || PaymentState.underpaid => colors.error,
      PaymentState.overpaid => colors.tertiary,
      _ => paidColor ?? colors.primary,
    };
    // Fills from empty when it first appears, then glides to each new
    // share as payments are added.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: statement.paidShare),
      duration: Motion.of(context, Motion.extraLong),
      curve: Motion.emphasizedDecelerate,
      builder: (context, share, _) => LinearProgressIndicator(
        value: share,
        minHeight: height,
        color: color,
        backgroundColor: track ?? colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}
