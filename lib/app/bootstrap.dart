import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pay_rent/app/app.dart';
import 'package:pay_rent/app/preference_keys.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/feedback/data/sentry_crash_reporter.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initializes services that must exist before the first frame, then
/// starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: preferenceKeys,
    ),
  );
  Intl.defaultLocale = 'en';
  final info = await PackageInfo.fromPlatform();

  // Before runApp, so that errors during the first frame are reported too.
  const reporter = SentryCrashReporter();
  if (prefs.getBool(crashReportsKey) ?? true) await reporter.start();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        crashReporterProvider.overrideWithValue(reporter),
        appVersionNameProvider.overrideWithValue(info.version),
      ],
      child: const PayRentApp(),
    ),
  );
}
