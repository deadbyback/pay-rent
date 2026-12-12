import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/app/app.dart';
import 'package:pay_rent/app/preference_keys.dart';
import 'package:pay_rent/app/theme/night_design.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/experiments/data/remote_experiment_source.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';

/// Preferences backed by memory, optionally pre-filled with [values].
Future<SharedPreferencesWithCache> createTestPreferences([
  Map<String, String> values = const {},
]) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: preferenceKeys,
    ),
  );
  for (final MapEntry(:key, :value) in values.entries) {
    await prefs.setString(key, value);
  }
  return prefs;
}

extension PumpApp on WidgetTester {
  /// Pumps the whole app with in-memory preferences. [night] turns on the
  /// "Night" design, which the other tests leave off.
  ///
  /// With a [database], the app reads and writes it for real; otherwise
  /// the current property is fixed to [property].
  Future<ProviderContainer> pumpApp({
    Map<String, String> preferences = const {},
    bool welcomed = true,
    Property? property,
    AppDatabase? database,
    List<Override> overrides = const [],
    NotificationService? notifications,
    CrashReporter? crashReporter,
    TariffCatalog tariffs = TariffCatalog.empty,
    ExperimentConfigSource? experimentConfig,
    bool night = false,
  }) async {
    // The app sets the currency of the property it shows; start clean.
    MoneyFormat.activeCurrency = 'UAH';
    final prefs = await createTestPreferences({
      if (welcomed) WelcomeStore.key: '1',
      ...preferences,
    });
    await pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(FakeClock(testNow)),
          notificationServiceProvider.overrideWithValue(
            notifications ?? FakeNotificationService(),
          ),
          crashReporterProvider.overrideWithValue(
            crashReporter ?? FakeCrashReporter(),
          ),
          // No network: no design test unless a test publishes one.
          experimentConfigSourceProvider.overrideWithValue(
            experimentConfig ?? FakeConfigSource(),
          ),
          // The bundle loads assets with real I/O, which widget tests
          // don't wait for.
          tariffCatalogProvider.overrideWithValue(AsyncData(tariffs)),
          installedVersionProvider.overrideWith(
            (ref) async => const AppVersion(0, 1, 0),
          ),
          if (database != null)
            appDatabaseProvider.overrideWithValue(database)
          else
            currentPropertyProvider.overrideWith(
              (ref) => Stream.value(property),
            ),
          // Most tests are written for the classic and "L" designs.
          nightDesignProvider.overrideWithValue(night),
          ...overrides,
        ],
        child: const PayRentApp(),
      ),
    );
    await pumpAndSettle();
    return ProviderScope.containerOf(element(find.byType(PayRentApp)));
  }
}
