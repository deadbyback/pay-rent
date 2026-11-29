import 'package:go_router/go_router.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/features/bills/presentation/bills_screen.dart';
import 'package:pay_rent/features/meters/presentation/meters_screen.dart';
import 'package:pay_rent/features/month/presentation/month_screen.dart';
import 'package:pay_rent/features/settings/presentation/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Route paths. Notification deep links will target these.
abstract final class AppRoutes {
  static const month = '/month';
  static const meters = '/meters';
  static const bills = '/bills';
  static const more = '/more';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.month,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.month,
                builder: (context, state) => const MonthScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.meters,
                builder: (context, state) => const MetersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bills,
                builder: (context, state) => const BillsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
