import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// How a [NightButton] looks.
enum NightButtonKind {
  /// The one main action of a screen: the role's plate gradient.
  gradient,

  /// The alternative path: `surfaceHigh` with a strong border.
  secondary,
}

/// Pill button of the "Night" design in two sizes: large (52) and medium
/// (44, for use inside a card or a row; its touch target is 48).
///
/// The heights are minimums: text at a large system scale grows the button.
/// A disabled button is for something the user cannot do yet, and the
/// screen says why next to it. While [loading] the label stays, a spinner
/// takes the icon's place, the width does not change and taps are ignored.
class NightButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.kind = NightButtonKind.gradient,
    this.medium = false,
    this.expand,
    this.icon,
    this.loading = false,
    super.key,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final NightButtonKind kind;
  final bool medium;

  /// Fill the available width. Large buttons do by default, medium ones
  /// (inside a card or a row) fit their label.
  final bool? expand;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final enabled = onPressed != null && !loading;
    final inert = onPressed == null;
    final height = medium ? 44.0 : 52.0;
    final fill = expand ?? !medium;

    final Color foreground;
    final Decoration decoration;
    final Color overlay;
    if (inert) {
      foreground = NightTokens.textMuted;
      decoration = BoxDecoration(
        color: kind == NightButtonKind.gradient ? night.surfaceHigh : null,
        border: kind == NightButtonKind.secondary
            ? Border.all(color: night.line)
            : null,
        borderRadius: BorderRadius.circular(999),
      );
      overlay = Colors.transparent;
    } else if (kind == NightButtonKind.gradient) {
      foreground = night.onPlate;
      decoration = BoxDecoration(
        gradient: night.plateGradient,
        borderRadius: BorderRadius.circular(999),
      );
      overlay = night.onPlate;
    } else {
      foreground = NightTokens.text;
      decoration = BoxDecoration(
        color: night.surfaceHigh,
        border: Border.all(color: night.borderStrong),
        borderRadius: BorderRadius.circular(999),
      );
      overlay = NightTokens.text;
    }

    final style = Theme.of(context).textTheme.labelLarge!
        .copyWith(color: foreground);
    final lead = loading
        ? SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: foreground,
              backgroundColor: Colors.transparent,
            ),
          )
        : icon == null
        ? null
        : Icon(icon, size: 20, color: foreground);

    return Semantics(
      button: true,
      enabled: !inert,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: fill ? null : 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: decoration,
            // The ripple is drawn on its own transparent Material above the
            // decoration, so an opaque ancestor can't hide the button.
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled ? onPressed : null,
                borderRadius: BorderRadius.circular(999),
                overlayColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.pressed)
                      ? overlay.withValues(alpha: 0.12)
                      : null,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height, minWidth: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (lead != null) ...[lead, const SizedBox(width: 8)],
                        Flexible(
                          child: Text(
                            label,
                            style: style,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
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
