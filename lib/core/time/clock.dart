import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Source of the current time. Inject it instead of calling
/// `DateTime.now()` so that time-dependent code is testable.
abstract interface class Clock {
  /// The current moment in UTC.
  DateTime now();
}

class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now().toUtc();
}

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();
