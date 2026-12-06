import 'package:pay_rent/features/experiments/data/remote_experiment_source.dart';
import 'package:pay_rent/features/experiments/data/usage_metrics.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';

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

class FakeConfigSource implements ExperimentConfigSource {
  new(this.config);

  ExperimentConfig? config;
  int fetches = 0;

  @override
  Future<ExperimentConfig?> fetch() async {
    fetches++;
    return config;
  }
}
