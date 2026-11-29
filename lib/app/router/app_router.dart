import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/features/bills/presentation/bills_screen.dart';
import 'package:pay_rent/features/meters/presentation/meter_form_screen.dart';
import 'package:pay_rent/features/meters/presentation/meters_screen.dart';
import 'package:pay_rent/features/month/presentation/month_screen.dart';
import 'package:pay_rent/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pay_rent/features/properties/presentation/property_screen.dart';
import 'package:pay_rent/features/settings/presentation/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:pay_rent/app/router/app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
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
                routes: [
                  // Forms cover the navigation bar, as in docs/DESIGN.md.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const MeterFormScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        MeterFormScreen(meterId: state.pathParameters['id']),
                  ),
                ],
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
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.property,
        builder: (context, state) => const PropertyScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
