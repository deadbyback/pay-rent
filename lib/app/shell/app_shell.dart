import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Scaffold with the bottom navigation bar shared by the four main tabs.
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the active tab returns to its first screen.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Symbols.calendar_month_rounded),
            selectedIcon: const Icon(Symbols.calendar_month_rounded, fill: 1),
            label: l10n.navMonth,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.speed_rounded),
            selectedIcon: const Icon(Symbols.speed_rounded, fill: 1),
            label: l10n.navMeters,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.receipt_long_rounded),
            selectedIcon: const Icon(Symbols.receipt_long_rounded, fill: 1),
            label: l10n.navBills,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.more_horiz_rounded),
            selectedIcon: const Icon(Symbols.more_horiz_rounded, fill: 1),
            label: l10n.navMore,
          ),
        ],
      ),
    );
  }
}
