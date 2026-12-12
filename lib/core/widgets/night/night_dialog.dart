import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';

/// A line in the list of consequences of a [NightDialog].
class NightConsequence {
  const new(this.text, {this.warning = false});

  final String text;

  /// A warning gets a `due` icon, otherwise a `plus` check.
  final bool warning;
}

/// Shows a dialog of the "Night" design: 16 from the side edges, the scrim
/// is `#08060A` at 72%. Back closes it like the secondary button.
Future<T?> showNightDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0xB808060A),
    builder: builder,
  );
}

/// Only for a decision whose consequences the user could miss: changing the
/// region, deleting an object, restoring from a copy. Never for an error
/// (that is a banner) and never for an undoable confirmation.
///
/// The title is the question, the list says what happens, and there are at
/// most two buttons: the main one named by the action (never "OK") and a
/// secondary one that says what stays.
class NightDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.primaryLabel,
    required this.secondaryLabel,
    this.consequences = const [],
    this.onPrimary,
    this.onSecondary,
    super.key,
  });

  final String title;
  final List<NightConsequence> consequences;
  final String primaryLabel;
  final String secondaryLabel;

  /// Defaults to closing with `true`.
  final VoidCallback? onPrimary;

  /// Defaults to closing with `false`.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: night.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.titleLarge!.copyWith(
                  fontSize: 20,
                  height: 26 / 20,
                  fontWeight: FontWeight.w700,
                  color: NightTokens.text,
                ),
              ),
            ),
            if (consequences.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (final line in consequences)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        line.warning
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle,
                        size: 20,
                        color: line.warning ? night.due : night.plus,
                        semanticLabel: line.warning ? '!' : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          line.text,
                          style: text.bodyMedium!.copyWith(
                            color: NightTokens.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 8),
            NightButton(
              label: primaryLabel,
              onPressed: onPrimary ?? () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 8),
            NightButton(
              kind: NightButtonKind.secondary,
              label: secondaryLabel,
              onPressed: onSecondary ?? () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
