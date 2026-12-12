import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// What a [NightBanner] says about the thing under it.
enum NightBannerKind {
  /// A hint that is not a problem, for example offline. Usually no title.
  info,

  /// Needs a look: an anomaly, a closed window, a low-confidence reading.
  due,

  /// Something failed. Read out at once by a screen reader.
  danger,
}

/// A block inside a screen that stays until its cause is gone. It does not
/// cover anything and is not a toast. Color is never the only cue: there is
/// always an icon and a sentence that says what happened and what to do.
class NightBanner extends StatelessWidget {
  const new({
    required this.kind,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.actions,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'an action needs both a label and a callback',
       );

  final NightBannerKind kind;
  final String message;
  final String? title;

  /// Optional text action, at least 48 high.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// More than one action, for example two text buttons in a [Wrap].
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final theme = Theme.of(context);
    final (Color accent, IconData icon) = switch (kind) {
      NightBannerKind.info => (NightTokens.textMuted, Icons.info_outline),
      NightBannerKind.due => (night.due, Icons.warning_amber_rounded),
      NightBannerKind.danger => (night.danger, Icons.error_rounded),
    };
    final border = kind == NightBannerKind.info ? night.borderStrong : accent;
    final titleColor = kind == NightBannerKind.info ? NightTokens.text : accent;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: night.surface,
          border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: titleColor,
                        ),
                      ),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: NightTokens.text,
                      ),
                    ),
                    ?actions,
                    if (actionLabel != null)
                      TextButton(
                        onPressed: onAction,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: EdgeInsets.zero,
                          foregroundColor: night.plateFrom,
                          alignment: Alignment.centerLeft,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          actionLabel!,
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: night.plateFrom,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
