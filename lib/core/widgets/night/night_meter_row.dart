import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/motion/motion.dart';

/// One meter in a list: collapsed it is a row, tapped it grows into a card
/// that holds [child] (the drum and the actions). One row is open at a time,
/// which the list takes care of.
///
/// The row is one button with the state "expanded / collapsed". The change
/// in usage is neutral; only an [anomaly] makes it `due` and adds a warning
/// icon, so the warning is never carried by color alone.
class NightMeterRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onTap,
    this.amount,
    this.delta,
    this.anomaly = false,
    this.anomalyLabel,
    this.child,
    super.key,
  });

  final IconData icon;
  final Color iconColor;

  /// The meter's name.
  final String title;

  /// The reading, or what is due.
  final String subtitle;

  /// Cost of the month for this meter.
  final String? amount;

  /// Change in usage since the last reading, with sign and unit.
  final String? delta;

  /// The change is out of the ordinary: shown in `due` with a warning icon.
  final bool anomaly;

  /// Said by screen readers when the change is an [anomaly], for example
  /// "Anomaly: more than usual".
  final String? anomalyLabel;

  final bool expanded;
  final VoidCallback onTap;

  /// What the open card holds.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(expanded ? 20 : 16);
    return AnimatedContainer(
      duration: Motion.of(context, Motion.medium),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: night.surface,
        borderRadius: radius,
        border: Border.all(color: expanded ? night.borderStrong : night.line),
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            label: [
              title,
              subtitle,
              ?amount,
              ?delta,
              if (anomaly) ?anomalyLabel,
            ].join(', '),
            excludeSemantics: true,
            onTap: onTap,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: night.surfaceHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: SizedBox.square(
                          dimension: 36,
                          child: Icon(icon, size: 20, color: iconColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: text.titleSmall!.copyWith(
                                color: NightTokens.text,
                              ),
                            ),
                            Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall!.copyWith(
                                color: NightTokens.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (amount != null || delta != null) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (amount case final a?)
                              Text(
                                a,
                                style: context.appTextStyles.amountRow.copyWith(
                                  color: NightTokens.text,
                                ),
                              ),
                            if (delta case final d?)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (anomaly) ...[
                                    Icon(
                                      Symbols.warning_rounded,
                                      size: 14,
                                      color: night.due,
                                    ),
                                    const SizedBox(width: 2),
                                  ],
                                  Text(
                                    d,
                                    style: text.bodySmall!.copyWith(
                                      color: anomaly
                                          ? night.due
                                          : NightTokens.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: Motion.of(context, Motion.medium),
                        child: const Icon(
                          Symbols.expand_more_rounded,
                          size: 20,
                          color: NightTokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.of(context, Motion.medium),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded && child != null
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: child,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
