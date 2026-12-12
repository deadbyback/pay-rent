import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/motion/page_transitions.dart';
import 'package:pay_rent/core/widgets/night/night_nav_bar.dart';
import 'package:pay_rent/features/month/presentation/month_providers.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Scaffold of the four main tabs in the "Night" design: the floating bar
/// with four labeled destinations and, on the first tab, the round scan
/// button above it.
class NightAppShell extends ConsumerWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final index = navigationShell.currentIndex;
    // A new version is offered on the More tab.
    final hasUpdate = ref.watch(availableUpdateProvider).value != null;
    return Scaffold(
      body: FadeThroughOnChange(index: index, child: navigationShell),
      // Meters has its own button to add a meter.
      floatingActionButton: index == 0 ? const _ScanButton() : null,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: NightNavBar(
            key: const Key('nav.bar'),
            selectedIndex: index,
            onSelected: (i) => navigationShell.goBranch(
              i,
              // Tapping the active tab returns to its first screen.
              initialLocation: i == index,
            ),
            destinations: [
              NightNavDestination(
                icon: Symbols.calendar_month_rounded,
                label: l10n.navMonth,
              ),
              NightNavDestination(
                icon: Symbols.speed_rounded,
                label: l10n.navMeters,
              ),
              NightNavDestination(
                icon: Symbols.receipt_long_rounded,
                label: l10n.navBills,
              ),
              NightNavDestination(
                icon: Symbols.more_horiz_rounded,
                label: l10n.navMore,
                badge: hasUpdate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the scanner for the next meter not read this month, or the meters
/// list when all are read.
class _ScanButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final night = context.night;
    final period = ref.watch(currentPeriodProvider);
    final next = ref.watch(meterRoundOfProvider(period.key)).value?.next;
    return Semantics(
      button: true,
      label: l10n.scanMeter,
      excludeSemantics: true,
      child: DecoratedBox(
        key: const Key('nav.scan'),
        decoration: BoxDecoration(
          gradient: night.plateGradient,
          shape: BoxShape.circle,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => next == null
                ? context.go(AppRoutes.meters)
                : context.push(AppRoutes.readingNew(next.id, scan: true)),
            child: SizedBox.square(
              dimension: 56,
              child: Icon(
                Symbols.photo_camera_rounded,
                color: night.onPlate,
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
