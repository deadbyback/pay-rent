import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'catalog_update_store.g.dart';

/// Directory prices the user chose not to apply, so they are not offered
/// again. A later price in the directory is offered as usual.
class CatalogUpdateStore {
  new(this._prefs);

  static const key = 'tariffs.catalog_dismissed';

  final SharedPreferencesWithCache _prefs;

  static String _entry(String chargeId, CatalogRate rate) =>
      '$chargeId@${rate.validFrom.toIso8601String().substring(0, 10)}';

  Set<String> get _dismissed => (_prefs.getString(key) ?? '')
      .split('\n')
      .where((e) => e.isNotEmpty)
      .toSet();

  bool isDismissed(String chargeId, CatalogRate rate) =>
      _dismissed.contains(_entry(chargeId, rate));

  Future<void> dismiss(String chargeId, List<CatalogRate> rates) =>
      _prefs.setString(
        key,
        {..._dismissed, for (final r in rates) _entry(chargeId, r)}.join('\n'),
      );
}

@Riverpod(keepAlive: true)
CatalogUpdateStore catalogUpdateStore(Ref ref) =>
    CatalogUpdateStore(ref.watch(sharedPreferencesProvider));
