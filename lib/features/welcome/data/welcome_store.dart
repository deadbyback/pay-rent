import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'welcome_store.g.dart';

/// Whether the welcome screen has done its job: the first place was set
/// up or a backup restored. Until then the app opens on it.
class WelcomeStore {
  new(this._prefs);

  static const key = 'app.welcome_done';

  final SharedPreferencesWithCache _prefs;

  bool get isDone => _prefs.getString(key) != null;

  Future<void> markDone() async {
    if (!isDone) await _prefs.setString(key, '1');
  }
}

@Riverpod(keepAlive: true)
WelcomeStore welcomeStore(Ref ref) =>
    WelcomeStore(ref.watch(sharedPreferencesProvider));
