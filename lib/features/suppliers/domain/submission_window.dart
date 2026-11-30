import 'package:freezed_annotation/freezed_annotation.dart';

part 'submission_window.freezed.dart';

/// The days of the month a supplier accepts meter readings.
///
/// A day is 1–[maxDay], or counted from the month's end: -1 is the last
/// day, -2 the one before it. When [toDay] comes before [fromDay] the
/// window runs into the next month, as electricity does: from the last
/// two days of a month to the 3rd of the next (`-2…3`).
@freezed
abstract class SubmissionWindow with _$SubmissionWindow {
  const factory({required int fromDay, required int toDay}) = _SubmissionWindow;

  const new _();

  /// Days that exist in every month.
  static const maxDay = 28;

  /// The furthest a day can be counted back from the month's end.
  static const minDay = -5;

  static bool isValidDay(int day) => day != 0 && day >= minDay && day <= maxDay;

  bool get isValid => isValidDay(fromDay) && isValidDay(toDay);

  /// Whether the window runs into the next month.
  bool get spansMonths => _sortKey(toDay) < _sortKey(fromDay);

  /// Day order inside any month: counted-back days come after day 28.
  static int _sortKey(int day) => day > 0 ? day : 100 + day;

  static DateTime _day(int year, int month, int day) {
    if (day > 0) return DateTime(year, month, day);
    // Day 0 of the next month is the last day of this one.
    return DateTime(year, month + 1, day + 1);
  }

  /// The window that opens in [month] of [year], as dates without time:
  /// the first and the last day readings are accepted.
  ({DateTime start, DateTime end}) opening(int year, int month) => (
    start: _day(year, month, fromDay),
    end: _day(year, spansMonths ? month + 1 : month, toDay),
  );

  /// The window that contains [date], or else the next one to open.
  ({DateTime start, DateTime end}) current(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    // The window that opened last month may still be open.
    for (var offset = -1; offset <= 1; offset++) {
      final w = opening(date.year, date.month + offset);
      if (!day.isAfter(w.end)) return w;
    }
    return opening(date.year, date.month + 2);
  }

  /// Whether readings are accepted on [date].
  bool isOpen(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final w = current(date);
    return !day.isBefore(w.start) && !day.isAfter(w.end);
  }
}
