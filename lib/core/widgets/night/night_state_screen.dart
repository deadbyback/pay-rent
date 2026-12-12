import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';

/// A whole screen that exists because something is missing: no permission,
/// no meters yet, nothing recognized. Not for a failed action (that is a
/// banner and a retry).
///
/// It never uses an error color: a missing permission is not an error. There
/// is always a way forward that does not need the missing thing, so
/// [secondaryLabel] should be set whenever the main action needs it.
class NightStateScreen extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.hint,
    this.extra,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  }) : assert(
         (secondaryLabel == null) == (onSecondary == null),
         'the secondary button needs both a label and a callback',
       );

  final IconData icon;

  /// Names the situation, for example "Нужен доступ к камере".
  final String title;

  /// Why, in one sentence, and what stays private.
  final String body;

  /// How to fix it in the system settings, with the real menu path.
  final String? hint;

  /// For example a "what to try" list.
  final Widget? extra;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 88,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: night.surfaceHigh,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Icon(icon, size: 40, color: night.plateFrom),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall!.copyWith(
                        fontSize: 22,
                        height: 28 / 22,
                        color: NightTokens.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium!.copyWith(color: NightTokens.text),
                  ),
                  if (hint != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      hint!,
                      textAlign: TextAlign.center,
                      style: text.bodySmall!.copyWith(
                        fontSize: 13,
                        color: NightTokens.textMuted,
                      ),
                    ),
                  ],
                  if (extra != null) ...[const SizedBox(height: 20), extra!],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NightButton(label: primaryLabel, onPressed: onPrimary),
              if (secondaryLabel != null) ...[
                const SizedBox(height: 8),
                NightButton(
                  kind: NightButtonKind.secondary,
                  label: secondaryLabel!,
                  onPressed: onSecondary,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
