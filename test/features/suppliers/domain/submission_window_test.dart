import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';

void main() {
  const gas = SubmissionWindow(fromDay: 1, toDay: 5);
  const power = SubmissionWindow(fromDay: -2, toDay: 3);

  test('a window inside one month', () {
    expect(gas.spansMonths, isFalse);
    final w = gas.opening(2026, 12);
    expect(w.start, DateTime(2026, 12));
    expect(w.end, DateTime(2026, 12, 5));
  });

  test('a window from the last two days to the 3rd of the next month', () {
    expect(power.spansMonths, isTrue);
    final w = power.opening(2026, 11);
    expect(w.start, DateTime(2026, 11, 29));
    expect(w.end, DateTime(2026, 12, 3));
    // February is shorter.
    expect(power.opening(2027, 2).start, DateTime(2027, 2, 27));
    // December runs into the next year.
    expect(power.opening(2026, 12).end, DateTime(2027, 1, 3));
  });

  test('current: the open window, or the next one', () {
    expect(gas.current(DateTime(2026, 12, 3)).start, DateTime(2026, 12));
    expect(gas.current(DateTime(2026, 12, 6)).start, DateTime(2027));
    expect(gas.isOpen(DateTime(2026, 12, 5, 23)), isTrue);
    expect(gas.isOpen(DateTime(2026, 12, 6)), isFalse);

    // On the 2nd, last month's electricity window is still open.
    expect(power.current(DateTime(2026, 12, 2)).start, DateTime(2026, 11, 29));
    expect(power.isOpen(DateTime(2026, 12, 2)), isTrue);
    expect(power.isOpen(DateTime(2026, 12, 15)), isFalse);
    expect(power.current(DateTime(2026, 12, 15)).start, DateTime(2026, 12, 30));
  });

  test('valid days', () {
    expect(gas.isValid, isTrue);
    expect(power.isValid, isTrue);
    expect(const SubmissionWindow(fromDay: 0, toDay: 5).isValid, isFalse);
    expect(const SubmissionWindow(fromDay: 1, toDay: 29).isValid, isFalse);
    expect(const SubmissionWindow(fromDay: -6, toDay: 3).isValid, isFalse);
  });
}
