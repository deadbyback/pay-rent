import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// Key-value store for small app preferences (language, theme).
///
/// Created once before `runApp` and injected with an override, so reads are
/// synchronous everywhere else.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw UnimplementedError('Override sharedPreferencesProvider in main.');
