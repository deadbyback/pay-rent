import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';

/// The moment tests run at, unless they set their own.
final testNow = DateTime.utc(2026, 11, 29, 10);

class FakeClock implements Clock {
  new(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class SequentialIdGenerator implements IdGenerator {
  int _next = 1;

  @override
  String newId() => 'id-${_next++}';
}
