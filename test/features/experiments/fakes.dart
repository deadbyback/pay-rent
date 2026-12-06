import 'package:pay_rent/features/experiments/data/usage_metrics.dart';

typedef RecordedMetric = ({
  String name,
  num value,
  Map<String, Object> attributes,
});

class RecordingUsageMetrics implements UsageMetrics {
  final sent = <RecordedMetric>[];

  Iterable<RecordedMetric> named(String name) =>
      sent.where((metric) => metric.name == name);

  @override
  void count(String name, {Map<String, Object> attributes = const {}}) =>
      sent.add((name: name, value: 1, attributes: attributes));

  @override
  void distribution(
    String name,
    num value, {
    String? unit,
    Map<String, Object> attributes = const {},
  }) => sent.add((name: name, value: value, attributes: attributes));
}
