import 'dart:convert';

import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/export/presentation/bill_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'message_options_store.g.dart';

/// Remembers what each property's bill message leaves out, so the next
/// month's message is ready as it was sent.
class MessageOptionsStore {
  new(this._prefs);

  static const key = 'export.message_options';

  final SharedPreferencesWithCache _prefs;

  Map<String, Object?> _all() {
    final raw = _prefs.getString(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, Object?>();
    } on FormatException {
      return {};
    }
  }

  BillMessageOptions optionsFor(String propertyId) {
    if (_all()[propertyId] case {
      'hidden': final List<Object?> hidden,
      'readings': final bool readings,
    }) {
      return BillMessageOptions(
        hiddenCharges: hidden.whereType<String>().toSet(),
        readings: readings,
      );
    }
    return const BillMessageOptions();
  }

  Future<void> save(String propertyId, BillMessageOptions options) {
    final all = _all()
      ..[propertyId] = {
        'hidden': options.hiddenCharges.toList()..sort(),
        'readings': options.readings,
      };
    return _prefs.setString(key, jsonEncode(all));
  }
}

@Riverpod(keepAlive: true)
MessageOptionsStore messageOptionsStore(Ref ref) =>
    MessageOptionsStore(ref.watch(sharedPreferencesProvider));
