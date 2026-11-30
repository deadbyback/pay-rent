import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/updates/data/github_update_source.dart';
import 'package:pay_rent/features/updates/data/update_check_store.dart';
import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'update_providers.g.dart';

/// Whether this build looks for new versions on GitHub Releases.
///
/// Only the APK that the Release workflow publishes there turns it on
/// (`--dart-define=PAYRENT_GITHUB_UPDATES=true`). Debug builds and builds
/// for Google Play, which updates apps itself, leave it off.
@Riverpod(keepAlive: true)
bool updateChecksSupported(Ref ref) =>
    const bool.fromEnvironment('PAYRENT_GITHUB_UPDATES');

/// The installed version, from the platform.
@Riverpod(keepAlive: true)
Future<AppVersion> installedVersion(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return AppVersion.tryParse(info.version) ?? const AppVersion(0, 0, 0);
}

@Riverpod(keepAlive: true)
UpdateSource updateSource(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return GitHubUpdateSource(client);
}

@Riverpod(keepAlive: true)
UpdateCheckStore updateCheckStore(Ref ref) =>
    UpdateCheckStore(ref.watch(sharedPreferencesProvider));

/// The user's "Check for updates" switch.
@Riverpod(keepAlive: true)
class UpdateChecksEnabled extends _$UpdateChecksEnabled {
  @override
  bool build() => ref.watch(updateCheckStoreProvider).enabled;

  Future<void> set({required bool enabled}) async {
    state = enabled;
    await ref.read(updateCheckStoreProvider).setEnabled(enabled: enabled);
  }
}

/// A release newer than the installed version; `null` when there is none,
/// checks are off or GitHub can't be reached and nothing was found before.
@Riverpod(keepAlive: true)
Future<AppUpdate?> availableUpdate(Ref ref) async {
  if (!ref.watch(updateChecksSupportedProvider) ||
      !ref.watch(updateChecksEnabledProvider)) {
    return null;
  }
  final store = ref.watch(updateCheckStoreProvider);
  final installed = await ref.watch(installedVersionProvider.future);
  var latest = store.latest;
  final now = ref.read(clockProvider).now();
  final checkedAt = store.checkedAt;
  if (checkedAt == null || now.difference(checkedAt) >= updateCheckInterval) {
    try {
      latest = await ref.read(updateSourceProvider).latest();
      await store.saveCheck(now, latest);
    } on Exception {
      // Offline or GitHub is down: keep what the last check found and try
      // again on the next launch.
    }
  }
  return latest != null && latest.version > installed ? latest : null;
}

/// How often the app asks GitHub for a new release.
const updateCheckInterval = Duration(days: 1);
