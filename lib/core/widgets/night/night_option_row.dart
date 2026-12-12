import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// One choice out of a short list (2 to 6), shown as a row with a radio:
/// the language of the app, the language of the receipt, the region.
///
/// Selected is a 2 px `plateFrom` border plus a filled dot, so the choice is
/// not carried by color alone. Not selected is a 1 px `line` border and a
/// ring. Put the rows of one group in a column with a label above them.
///
/// [position] and [count] (1-based) are read out as "1 of 4".
class NightOptionRow extends StatelessWidget {
  const new({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.position,
    this.count,
    super.key,
  });

  final String title;

  /// A line about what the option means, not what it is called.
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  /// For example a status chip on the right.
  final Widget? trailing;
  final int? position;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: selected,
      button: true,
      enabled: onTap != null,
      label: [
        title,
        ?subtitle,
        if (position != null && count != null) '$position / $count',
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: night.surface,
            border: Border.all(
              color: selected ? night.plateFrom : night.line,
              width: selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? NightTokens.text.withValues(alpha: 0.12)
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _Radio(selected: selected),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: text.titleMedium!.copyWith(
                              color: NightTokens.text,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: text.bodySmall!.copyWith(
                                color: NightTokens.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 8),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const new({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    return SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? night.plateFrom : night.borderStrong,
            width: 2,
          ),
        ),
        child: selected
            ? Center(
                child: SizedBox.square(
                  dimension: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: night.plateFrom,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
