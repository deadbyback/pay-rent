import 'package:sentry_flutter/sentry_flutter.dart';

/// Anonymous usage numbers for the design test: counts and durations only,
/// never readings, amounts, photos, addresses or names.
abstract interface class UsageMetrics {
  void count(String name, {Map<String, Object> attributes = const {}});

  /// A measured value, such as seconds spent on a screen.
  void distribution(
    String name,
    num value, {
    String? unit,
    Map<String, Object> attributes = const {},
  });
}

/// Sends nothing.
class NoUsageMetrics implements UsageMetrics {
  const new();

  @override
  void count(String name, {Map<String, Object> attributes = const {}}) {}

  @override
  void distribution(
    String name,
    num value, {
    String? unit,
    Map<String, Object> attributes = const {},
  }) {}
}

/// Sends metrics to Sentry (EU), alongside crash reports. Without a running
/// Sentry client (no key, or crash reports off) the calls do nothing.
class SentryUsageMetrics implements UsageMetrics {
  const new();

  static const _prefix = 'payrent.';

  @override
  void count(String name, {Map<String, Object> attributes = const {}}) {
    if (!Sentry.isEnabled) return;
    Sentry.metrics.count(
      '$_prefix$name',
      1,
      attributes: _attributes(attributes),
    );
  }

  @override
  void distribution(
    String name,
    num value, {
    String? unit,
    Map<String, Object> attributes = const {},
  }) {
    if (!Sentry.isEnabled) return;
    Sentry.metrics.distribution(
      '$_prefix$name',
      value,
      unit: unit,
      attributes: _attributes(attributes),
    );
  }

  static Map<String, SentryAttribute> _attributes(Map<String, Object> values) =>
      {
        for (final MapEntry(:key, :value) in values.entries)
          key: switch (value) {
            final int v => SentryAttribute.int(v),
            final double v => SentryAttribute.double(v),
            final bool v => SentryAttribute.bool(v),
            _ => SentryAttribute.string('$value'),
          },
      };
}
