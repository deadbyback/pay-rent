import 'package:pay_rent/features/experiments/data/usage_metrics.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

/// The events the design test measures. Each one carries the design on
/// screen, the test period, the day of the test and the tester's random
/// id, so that both designs can be compared for the same person.
///
/// Nothing is sent unless the tester is in the test and agreed.
class DesignMetrics {
  new({
    required this._sink,
    required this._enabled,
    required this._state,
    required this._config,
    required this._now,
  });

  final UsageMetrics _sink;
  final bool Function() _enabled;
  final DesignState Function() _state;
  final ExperimentConfig Function() _config;
  final DateTime Function() _now;

  /// Longer than this on one reading means the user left the screen open;
  /// such a time says nothing about the design.
  static const maxEntryTime = Duration(minutes: 30);

  /// A new reading was saved [elapsed] after its screen opened.
  void readingSaved({required ReadingSource source, Duration? elapsed}) {
    final attributes = {'source': source.dbName};
    _count('reading.saved', attributes);
    if (elapsed != null && elapsed <= maxEntryTime) {
      _distribution(
        'reading.entry_time',
        elapsed.inMilliseconds / 1000,
        'second',
        attributes,
      );
    }
  }

  void billOpened() => _count('bill.opened');

  /// A bill left the app as [format] (`pdf`, `image` or `text`).
  void billShared(String format) => _count('bill.shared', {'format': format});

  /// The app was used today. Once a day, for retention.
  void activeDay() => _count('app.active_day');

  void switched({required UiDesign from, required UiDesign to}) =>
      _count('design.switched', {'from': from.code, 'to': to.code});

  /// The tester's 1–5 score for [design] after [phase].
  void rated(UiDesign design, ExperimentPhase phase, int score) =>
      _distribution('design.rating', score, null, {
        'rated_design': design.code,
        'rated_phase': phase.code,
      });

  void preferred(UiDesign design) =>
      _count('design.preference', {'preferred': design.code});

  void _count(String name, [Map<String, Object> extra = const {}]) {
    final attributes = _attributes(extra);
    if (attributes != null) _sink.count(name, attributes: attributes);
  }

  void _distribution(
    String name,
    num value,
    String? unit,
    Map<String, Object> extra,
  ) {
    final attributes = _attributes(extra);
    if (attributes != null) {
      _sink.distribution(name, value, unit: unit, attributes: attributes);
    }
  }

  Map<String, Object>? _attributes(Map<String, Object> extra) {
    if (!_enabled()) return null;
    final state = _state();
    final enrollment = state.enrollment;
    final phase = state.phase;
    if (enrollment == null || phase == null) return null;
    return {
      'experiment': _config().id,
      'tester': enrollment.tester,
      'design': state.design.code,
      'design_source': state.source.name,
      'phase': phase.code,
      'first': enrollment.first.code,
      'day': enrollment.dayAt(_now()),
      ...extra,
    };
  }
}
