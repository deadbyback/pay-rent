import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// One segment of a [NightSegmented].
class NightSegment<T> {
  const new({required this.value, required this.label});

  final T value;
  final String label;
}

/// Two to four peer choices in one row: delivery channel, receipt format,
/// payment method. Exactly one is selected.
///
/// The selected pill is a solid `plateFrom` with `onPlate` text, never a
/// gradient. Each pill is at least 44 high inside a 48 touch target.
class NightSegmented<T> extends StatelessWidget {
  const new({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(
         segments.length >= 2 && segments.length <= 4,
         'a segmented control holds two to four segments',
       );

  final List<NightSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final style = Theme.of(context).textTheme.labelLarge!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _Pill(
                label: segments[i].label,
                selected: segments[i].value == selected,
                position: i + 1,
                count: segments.length,
                onTap: () => onChanged(segments[i].value),
                night: night,
                style: style,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.position,
    required this.count,
    required this.onTap,
    required this.night,
    required this.style,
  });

  final String label;
  final bool selected;
  final int position;
  final int count;
  final VoidCallback onTap;
  final NightTokens night;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? night.onPlate : NightTokens.text;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      checked: selected,
      button: true,
      label: '$label, $position / $count',
      excludeSemantics: true,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? night.plateFrom : night.surfaceHigh,
              border: selected ? null : Border.all(color: night.borderStrong),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(999),
                overlayColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.pressed)
                      ? foreground.withValues(alpha: 0.12)
                      : null,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: style.copyWith(
                          color: foreground,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
