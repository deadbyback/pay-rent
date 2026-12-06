import 'dart:convert';

import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the design test keeps on the phone.
class ExperimentStore {
  new(this._prefs);

  static const enrollmentKey = 'experiments.design.enrollment';
  static const overrideKey = 'experiments.design.override';
  static const chosenKey = 'experiments.design.chosen';
  static const ratedKey = 'experiments.design.rated';
  static const usageStatsKey = 'experiments.usage_stats';
  static const consentAskedKey = 'experiments.consent_asked';
  static const configKey = 'experiments.config';
  static const configCheckedAtKey = 'experiments.config_checked_at';
  static const activeDayKey = 'experiments.active_day';

  /// Keys this store owns; pass them to the preferences cache.
  static const Set<String> keys = {
    enrollmentKey,
    overrideKey,
    chosenKey,
    ratedKey,
    usageStatsKey,
    consentAskedKey,
    configKey,
    configCheckedAtKey,
    activeDayKey,
  };

  final SharedPreferencesWithCache _prefs;

  Enrollment? get enrollment => _json(enrollmentKey, Enrollment.tryParse);

  Future<void> setEnrollment(Enrollment value) =>
      _prefs.setString(enrollmentKey, jsonEncode(value.toJson()));

  DesignOverride? get override =>
      DesignOverride.tryParse(_prefs.getString(overrideKey));

  Future<void> setOverride(DesignOverride? value) => value == null
      ? _prefs.remove(overrideKey)
      : _prefs.setString(overrideKey, value.encode());

  UiDesign? get chosen => UiDesign.tryParse(_prefs.getString(chosenKey));

  Future<void> setChosen(UiDesign value) =>
      _prefs.setString(chosenKey, value.code);

  /// Test periods the tester already rated.
  Set<ExperimentPhase> get rated => {
    for (final code in _prefs.getStringList(ratedKey) ?? const <String>[])
      ?ExperimentPhase.tryParse(code),
  };

  Future<void> addRated(ExperimentPhase phase) => _prefs.setStringList(
    ratedKey,
    {...rated, phase}.map((p) => p.code).toList(),
  );

  /// Usage stats are off until the user agrees.
  bool get usageStats => _prefs.getBool(usageStatsKey) ?? false;

  Future<void> setUsageStats({required bool enabled}) async {
    await _prefs.setBool(usageStatsKey, enabled);
    await _prefs.setBool(consentAskedKey, true);
  }

  bool get consentAsked => _prefs.getBool(consentAskedKey) ?? false;

  /// The config seen at the last successful check.
  ExperimentConfig? get config => _json(configKey, ExperimentConfig.tryParse);

  DateTime? get configCheckedAt {
    final millis = _prefs.getInt(configCheckedAtKey);
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  Future<void> saveConfig(DateTime at, ExperimentConfig? config) async {
    await _prefs.setInt(configCheckedAtKey, at.millisecondsSinceEpoch);
    if (config == null) {
      await _prefs.remove(configKey);
    } else {
      await _prefs.setString(configKey, jsonEncode(config.toJson()));
    }
  }

  /// The last local day counted as active, as `yyyy-mm-dd`.
  String? get activeDay => _prefs.getString(activeDayKey);

  Future<void> setActiveDay(String day) => _prefs.setString(activeDayKey, day);

  T? _json<T>(String key, T? Function(Object?) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return parse(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }
}
