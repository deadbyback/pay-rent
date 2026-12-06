import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/core/motion/page_transitions.dart';
import 'package:pay_rent/features/experiments/presentation/design_experiment_host.dart';
import 'package:pay_rent/features/month/presentation/month_providers.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Scaffold with the menu capsule shared by the four main tabs: two tabs,
/// the camera in the middle, two tabs.
class AppShell extends ConsumerWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // A new version is offered on the More tab.
    final hasUpdate = ref.watch(availableUpdateProvider).value != null;
    final index = navigationShell.currentIndex;
    void go(int i) => navigationShell.goBranch(
      i,
      // Tapping the active tab returns to its first screen.
      initialLocation: i == index,
    );
    return DesignExperimentHost(
      child: Scaffold(
        body: FadeThroughOnChange(index: index, child: navigationShell),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: MenuCapsule(
              children: [
                _Tab(
                  key: const Key('nav.month'),
                  icon: Symbols.calendar_month_rounded,
                  label: l10n.navMonth,
                  selected: index == 0,
                  onTap: () => go(0),
                ),
                _Tab(
                  key: const Key('nav.meters'),
                  icon: Symbols.speed_rounded,
                  label: l10n.navMeters,
                  selected: index == 1,
                  onTap: () => go(1),
                ),
                const _CameraButton(),
                _Tab(
                  key: const Key('nav.bills'),
                  icon: Symbols.receipt_long_rounded,
                  label: l10n.navBills,
                  selected: index == 2,
                  onTap: () => go(2),
                ),
                _Tab(
                  key: const Key('nav.more'),
                  icon: Symbols.more_horiz_rounded,
                  label: l10n.navMore,
                  selected: index == 3,
                  badge: hasUpdate,
                  onTap: () => go(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted capsule: glass over the base, a hairline edge, no shadow.
class MenuCapsule extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? const Color(0xB828292D) : const Color(0xCCFFFFFF),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: dark ? const Color(0x14FFFFFF) : const Color(0x14111111),
            ),
          ),
          child: SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  for (final child in children)
                    if (child is _CameraButton)
                      child
                    else
                      Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? scheme.onSurface : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Badge(
                isLabelVisible: badge,
                alignment: const AlignmentDirectional(0.6, -0.8),
                child: Icon(
                  icon,
                  size: 22,
                  fill: selected ? 1 : 0,
                  color: selected ? scheme.surface : color,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The camera in the middle of the capsule: opens the scanner for the
/// next meter not read this month, or the meters list when all are read.
class _CameraButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(currentPeriodProvider);
    final next = ref.watch(meterRoundOfProvider(period.key)).value?.next;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Tooltip(
        message: l10n.scanMeter,
        child: Material(
          key: const Key('nav.scan'),
          color: AppColorSchemes.accent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => next == null
                ? context.go(AppRoutes.meters)
                : context.push(AppRoutes.readingNew(next.id, scan: true)),
            child: const SizedBox.square(
              dimension: 58,
              child: Icon(
                Symbols.photo_camera_rounded,
                color: Color(0xFF111111),
                fill: 1,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
