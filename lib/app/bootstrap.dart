import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/app.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initializes services that must exist before the first frame, then
/// starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: SharedPrefsSettingsRepository.keys,
    ),
  );
  Intl.defaultLocale = 'en';

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const PayRentApp(),
    ),
  );
}
