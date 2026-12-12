import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// A destination of a [NightNavBar].
class NightNavDestination {
  const new({required this.icon, required this.label, this.badge = false});

  final IconData icon;
  final String label;

  /// A dot on the icon: something new waits behind this destination.
  final bool badge;
}

/// A floating bottom bar with four destinations: an icon in a 56 x 30 pill
/// and a 12 / 16 label. The active one gets a `surfaceHigh` pill, an icon in
/// the plate color and a bold label in `text`.
///
/// Icon and label always go together. The whole cell is the touch target.
/// The label wraps to two lines at a large font and the bar grows, labels
/// are never cut. Hide the bar on the camera, confirm, export and
/// onboarding screens.
class NightNavBar extends StatelessWidget {
  const new({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(
         destinations.length >= 2 && destinations.length <= 5,
         'a bar holds two to five destinations',
       );

  final List<NightNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: night.surface,
            border: Border.all(color: night.line),
            borderRadius: BorderRadius.circular(24),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == selectedIndex,
                      button: true,
                      label:
                          '${destinations[i].label}, ${i + 1} / '
                          '${destinations.length}',
                      excludeSemantics: true,
                      onTap: () => onSelected(i),
                      child: InkWell(
                        onTap: () => onSelected(i),
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 8,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 56,
                                height: 30,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: i == selectedIndex
                                        ? night.surfaceHigh
                                        : null,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Badge(
                                    isLabelVisible: destinations[i].badge,
                                    smallSize: 8,
                                    backgroundColor: night.due,
                                    alignment: const AlignmentDirectional(
                                      0.5,
                                      -0.6,
                                    ),
                                    child: Icon(
                                      destinations[i].icon,
                                      size: 22,
                                      color: i == selectedIndex
                                          ? night.plateFrom
                                          : NightTokens.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                destinations[i].label,
                                textAlign: TextAlign.center,
                                style: text.bodySmall!.copyWith(
                                  fontWeight: i == selectedIndex
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: i == selectedIndex
                                      ? NightTokens.text
                                      : NightTokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
