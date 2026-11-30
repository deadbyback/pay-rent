import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the update setting and the last check, so that the app asks
/// GitHub at most once a day and still shows a found update offline.
class UpdateCheckStore {
  new(this._prefs);

  static const enabledKey = 'updates.enabled';
  static const checkedAtKey = 'updates.checked_at';
  static const latestVersionKey = 'updates.latest_version';
  static const latestUrlKey = 'updates.latest_url';

  /// Keys this store owns; pass them to the preferences cache.
  static const Set<String> keys = {
    enabledKey,
    checkedAtKey,
    latestVersionKey,
    latestUrlKey,
  };

  final SharedPreferencesWithCache _prefs;

  /// Update checks are on unless the user turned them off.
  bool get enabled => _prefs.getBool(enabledKey) ?? true;

  Future<void> setEnabled({required bool enabled}) =>
      _prefs.setBool(enabledKey, enabled);

  DateTime? get checkedAt {
    final millis = _prefs.getInt(checkedAtKey);
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  /// The latest release seen at the last successful check.
  AppUpdate? get latest {
    final version = AppVersion.tryParse(
      _prefs.getString(latestVersionKey) ?? '',
    );
    final url = Uri.tryParse(_prefs.getString(latestUrlKey) ?? '');
    if (version == null || url == null || !url.hasScheme) return null;
    return AppUpdate(version: version, downloadUrl: url);
  }

  Future<void> saveCheck(DateTime at, AppUpdate? latest) async {
    await _prefs.setInt(checkedAtKey, at.millisecondsSinceEpoch);
    if (latest == null) {
      await _prefs.remove(latestVersionKey);
      await _prefs.remove(latestUrlKey);
    } else {
      await _prefs.setString(latestVersionKey, latest.version.toString());
      await _prefs.setString(latestUrlKey, latest.downloadUrl.toString());
    }
  }
}
