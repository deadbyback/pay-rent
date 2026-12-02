import 'package:local_auth/local_auth.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_lock.g.dart';

/// The phone's own screen lock: fingerprint, face, PIN, pattern or
/// password, whichever the user set up.
abstract interface class DeviceAuth {
  /// The phone has a screen lock the app can ask for.
  Future<bool> isAvailable();

  /// Shows the system prompt; `true` once the user is recognized.
  Future<bool> authenticate(String reason);
}

class LocalDeviceAuth implements DeviceAuth {
  new([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
DeviceAuth deviceAuth(Ref ref) => LocalDeviceAuth();

/// Whether the app asks for the phone's screen lock when it opens.
class AppLockStore {
  new(this._prefs);

  static const key = 'security.app_lock';

  final SharedPreferencesWithCache _prefs;

  bool get isEnabled => _prefs.getBool(key) ?? false;

  Future<void> setEnabled({required bool enabled}) =>
      _prefs.setBool(key, enabled);
}

@Riverpod(keepAlive: true)
AppLockStore appLockStore(Ref ref) =>
    AppLockStore(ref.watch(sharedPreferencesProvider));

/// The lock setting, for the More tab and the lock gate.
@Riverpod(keepAlive: true)
class AppLockEnabled extends _$AppLockEnabled {
  @override
  bool build() => ref.watch(appLockStoreProvider).isEnabled;

  Future<void> set({required bool enabled}) async {
    state = enabled;
    await ref.read(appLockStoreProvider).setEnabled(enabled: enabled);
  }
}
