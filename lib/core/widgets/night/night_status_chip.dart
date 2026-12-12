import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// The meaning of a [NightStatusChip]. Four colors only: a status never
/// borrows a utility color or the plate accent.
enum NightStatus {
  /// Done and confirmed: paid, confirmed, sent.
  plus,

  /// Needs attention soon: due, under review, partial.
  due,

  /// Overdue.
  danger,

  /// Neutral and not final: draft, not sent, waiting for payment.
  muted,

  /// Neutral and final: a closed bill.
  closed,
}

/// State of a bill, a payment or a reading: an icon (14) and a word.
/// Not interactive. Color only reinforces the word and the icon.
class NightStatusChip extends StatelessWidget {
  const new({
    required this.label,
    required this.status,
    required this.icon,
    super.key,
  });

  final String label;
  final NightStatus status;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final color = switch (status) {
      NightStatus.plus => night.plus,
      NightStatus.due => night.due,
      NightStatus.danger => night.danger,
      NightStatus.muted => NightTokens.textMuted,
      NightStatus.closed => NightTokens.text,
    };
    final filled = status == NightStatus.closed;
    final style = Theme.of(context).textTheme.labelMedium!
        .copyWith(color: color);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? night.surfaceHigh : null,
          border: filled
              ? null
              : Border.all(color: color.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(child: Text(label, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}
