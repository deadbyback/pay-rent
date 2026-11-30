import 'package:pay_rent/features/ocr/data/scan_frame_store.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';

/// Every preference key the app reads, for the preferences cache.
const Set<String> preferenceKeys = {
  ...SharedPrefsSettingsRepository.keys,
  ScanFrameStore.key,
};
