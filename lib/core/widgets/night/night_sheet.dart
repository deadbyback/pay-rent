import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';

/// Shows a bottom sheet of the "Night" design: edge to edge, radius 28 at
/// the top, a handle, the scrim behind. It closes by the handle, a swipe
/// down, Back or a "cancel" button.
Future<T?> showNightSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final night = context.night;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: night.surface,
    barrierColor: const Color(0xB8000000),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: builder,
  );
}

/// The content of a sheet: a handle, a title of 20 / 26, a body, the main
/// button at the bottom and a text "cancel" under it.
///
/// A short form or a choice that belongs to the screen under it, with at
/// most six rows.
class NightSheet extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    required this.primaryLabel,
    required this.onPrimary,
    required this.cancelLabel,
    this.onCancel,
    this.primaryLoading = false,
    super.key,
  });

  final String title;
  final Widget child;
  final String primaryLabel;

  /// Null disables the main button; the screen says why next to it.
  final VoidCallback? onPrimary;
  final String cancelLabel;

  /// Defaults to closing the sheet.
  final VoidCallback? onCancel;
  final bool primaryLoading;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 36,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: night.borderStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),
              child,
              const SizedBox(height: 16),
              NightButton(
                label: primaryLabel,
                onPressed: onPrimary,
                loading: primaryLoading,
              ),
              Center(
                child: TextButton(
                  onPressed: onCancel ?? () => Navigator.of(context).maybePop(),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: night.plateFrom,
                  ),
                  child: Text(
                    cancelLabel,
                    style: text.labelLarge!.copyWith(color: night.plateFrom),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
