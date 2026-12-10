import 'package:shared_preferences/shared_preferences.dart';

/// What the sync service remembers between runs.
class SyncPrefs {
  const new(this._prefs);

  static const enabledKey = 'sync.enabled';
  static const cursorKey = 'sync.cursor';
  static const accountKey = 'sync.account';
  static const lastSyncedKey = 'sync.last_synced';

  static const Set<String> keys = {
    enabledKey,
    cursorKey,
    accountKey,
    lastSyncedKey,
  };

  final SharedPreferencesWithCache _prefs;

  /// The user's switch. Syncing also needs a session.
  bool get enabled => _prefs.getBool(enabledKey) ?? false;

  Future<void> setEnabled({required bool on}) => _prefs.setBool(enabledKey, on);

  /// Opaque position of this phone in the server's changes, for the account
  /// in [account].
  String? get cursor => _prefs.getString(cursorKey);

  Future<void> setCursor(String? value) => value == null
      ? _prefs.remove(cursorKey)
      : _prefs.setString(cursorKey, value);

  /// The account the cursor and the queue belong to.
  String? get account => _prefs.getString(accountKey);

  Future<void> setAccount(String value) => _prefs.setString(accountKey, value);

  DateTime? get lastSynced {
    final text = _prefs.getString(lastSyncedKey);
    return text == null ? null : DateTime.tryParse(text);
  }

  Future<void> setLastSynced(DateTime value) =>
      _prefs.setString(lastSyncedKey, value.toUtc().toIso8601String());
}
