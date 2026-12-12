import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/features/backup/presentation/backup_screen.dart';
import 'package:pay_rent/features/experiments/presentation/design_switch.dart';
import 'package:pay_rent/features/export/presentation/export_screen.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_screen.dart';
import 'package:pay_rent/features/meters/presentation/meter_form_screen.dart';
import 'package:pay_rent/features/meters/presentation/meters_screen.dart';
import 'package:pay_rent/features/month/presentation/fresh_month_screen.dart';
import 'package:pay_rent/features/month/presentation/month_screen.dart';
import 'package:pay_rent/features/month/presentation/night_month_screen.dart';
import 'package:pay_rent/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pay_rent/features/properties/presentation/property_screen.dart';
import 'package:pay_rent/features/readings/presentation/meter_detail_screen.dart';
import 'package:pay_rent/features/readings/presentation/reading_form_screen.dart';
import 'package:pay_rent/features/readings/presentation/replace_meter_screen.dart';
import 'package:pay_rent/features/reminders/presentation/reminders_screen.dart';
import 'package:pay_rent/features/report/presentation/report_screen.dart';
import 'package:pay_rent/features/settings/presentation/language_screen.dart';
import 'package:pay_rent/features/settings/presentation/settings_screen.dart';
import 'package:pay_rent/features/statements/presentation/bill_screen.dart';
import 'package:pay_rent/features/statements/presentation/bills_screen.dart';
import 'package:pay_rent/features/statements/presentation/fresh_bill_screen.dart';
import 'package:pay_rent/features/statements/presentation/fresh_bills_screen.dart';
import 'package:pay_rent/features/statements/presentation/night_bills_screen.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_form_screen.dart';
import 'package:pay_rent/features/sync/presentation/account_screen.dart';
import 'package:pay_rent/features/tariffs/presentation/charge_form_screen.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_screen.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';
import 'package:pay_rent/features/welcome/presentation/welcome_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:pay_rent/app/router/app_routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: ref.read(welcomeStoreProvider).isDone
        ? AppRoutes.month
        : AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.month,
                builder: (context, state) => const DesignSwitch(
                  classic: MonthScreen(),
                  fresh: FreshMonthScreen(),
                  night: NightMonthScreen(),
                ),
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
                        MeterDetailScreen(meterId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => MeterFormScreen(
                          meterId: state.pathParameters['id'],
                        ),
                      ),
                      GoRoute(
                        path: 'replace',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ReplaceMeterScreen(
                          meterId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'supplier',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => SupplierFormScreen(
                          meterId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'readings/new',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ReadingFormScreen(
                          meterId: state.pathParameters['id']!,
                          scan: state.uri.queryParameters['scan'] == '1',
                        ),
                      ),
                      GoRoute(
                        path: 'readings/:readingId',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ReadingFormScreen(
                          meterId: state.pathParameters['id']!,
                          readingId: state.pathParameters['readingId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bills,
                builder: (context, state) => const DesignSwitch(
                  classic: BillsScreen(),
                  fresh: FreshBillsScreen(),
                  night: NightBillsScreen(),
                ),
                routes: [
                  GoRoute(
                    path: ':period',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) {
                      final period = state.pathParameters['period']!;
                      final pay = state.uri.queryParameters['pay'] == '1';
                      return DesignSwitch(
                        classic: BillScreen(
                          periodKey: period,
                          openPayment: pay,
                        ),
                        fresh: FreshBillScreen(
                          periodKey: period,
                          openPayment: pay,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'export',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ExportScreen(
                          periodKey: state.pathParameters['period']!,
                        ),
                      ),
                    ],
                  ),
                ],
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
      GoRoute(
        path: AppRoutes.reminders,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: AppRoutes.report,
        builder: (context, state) => const ReportScreen(),
      ),
      GoRoute(
        path: AppRoutes.backup,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: AppRoutes.tariffs,
        builder: (context, state) => const TariffsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                ChargeFormScreen(presetId: state.uri.queryParameters['preset']),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                ChargeFormScreen(chargeId: state.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
