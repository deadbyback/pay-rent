import 'package:pay_rent/features/app_lock/data/app_lock.dart';
import 'package:pay_rent/features/experiments/data/experiment_store.dart';
import 'package:pay_rent/features/export/data/message_options_store.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/data/sample_uploader.dart';
import 'package:pay_rent/features/ocr/data/scan_frame_store.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/sync/data/sync_prefs.dart';
import 'package:pay_rent/features/tariffs/data/catalog_update_store.dart';
import 'package:pay_rent/features/updates/data/update_check_store.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';

/// Every preference key the app reads, for the preferences cache.
const Set<String> preferenceKeys = {
  ...SharedPrefsSettingsRepository.keys,
  ScanFrameStore.key,
  crashReportsKey,
  ...UpdateCheckStore.keys,
  RecognitionSamples.consentKey,
  RecognitionSamples.uploadKey,
  ...SampleUploader.keys,
  WelcomeStore.key,
  CatalogUpdateStore.key,
  AppLockStore.key,
  MessageOptionsStore.key,
  ...ExperimentStore.keys,
  ...SyncPrefs.keys,
};
